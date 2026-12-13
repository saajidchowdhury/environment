"""Deterministic mechanics for the /morning skill: scan, fetch, archive, done.

scan lists every job on every configured remote that is in progress or ended
since the cutoff, with no judgment about which project it belongs to: the agent
decides that by hand.  Per remote, by what it has:
  history (milan)  -- Slurm accounting (`suc -p -S <cutoff>`);
  queue only       -- workstation Slurm without accounting (debroglie): squeue,
                      plus the process and run_metadata.txt checks below;
  neither (gibbs)  -- live p.pid files and processes whose cwd is under a root,
                      plus every run_metadata.txt under a root changed since
                      the cutoff.
A second ssh round per remote probes each job's directory: output directory,
end= line, finished seeds per [[ensemble]] complete_glob, size.  All remotes
run in parallel under one deadline (default 120 s); a remote that misses it
keeps what it printed and is reported as an issue.

Units: sizes MB, times local; remotes are assumed to share this time zone.
"""

import argparse
import json
import re
import shlex
import shutil
import subprocess
import sys
import time
import tomllib
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, time as dtime, timedelta
from pathlib import Path

CONFIG_NAME = ".morning.toml"
STATE_NAME = ".morning-state.json"
SCAN_NAME = ".morning-scan.json"
SOURCE_NAME = ".morning-source"
DEADLINE_S = 120
MEETING_TIME = dtime(9, 30)
NUMBERED = re.compile(r"^\d+[a-z]?-")
STAMP = re.compile(r"^\d{4}-\d\d-\d\d@\d\d\.\d\d\.\d\d$")
HISTORY_FIELDS = ("end", "name", "id", "partition", "state", "start",
                  "elapsed", "cpus", "nodes", "submit", "workdir")
QUEUE_FIELDS = ("id", "name", "state", "start", "elapsed", "nodes", "partition",
                "cpus", "workdir")
SHELLS = re.compile(r"^(-?(ba|z|fi)?sh|sshd:|tmux|screen|less|vim?|nvim)$")

# Phase 1, after ROOTS=(...) CUTOFF= HISTORY= QUEUE=0|1 PROCS=0|1.  Lines:
# H <suc -p row> | Q <squeue row> | C pid etimes cwd args | D pid dir | M dir
LIST_SH = r"""
me=$(id -un)
if [ -n "$HISTORY" ]; then eval "$HISTORY" | sed -u 's/^/H\t/'; fi
if [ "$QUEUE" = 1 ]; then
  squeue -h -u "$me" -o '%i|%j|%T|%S|%M|%N|%P|%C|%Z' | sed -u 's/^/Q\t/'
fi
if [ "$PROCS" = 1 ]; then
  ps -u "$me" -o pid=,etimes=,args= | while read -r pid et args; do
    cwd=$(readlink "/proc/$pid/cwd" 2>/dev/null) || continue
    for r in "${ROOTS[@]}"; do
      case "$cwd" in "$r"/*) printf 'C\t%s\t%s\t%s\t%s\n' "$pid" "$et" "$cwd" "${args:0:120}";; esac
    done
  done
  find "${ROOTS[@]}" -maxdepth 3 -name p.pid 2>/dev/null | while read -r f; do
    pid=$(head -c 32 "$f" | tr -dc 0-9)
    [ -n "$pid" ] && [ -d "/proc/$pid" ] && printf 'D\t%s\t%s\n' "$pid" "$(dirname "$f")"
  done
  find "${ROOTS[@]}" -maxdepth 4 -name run_metadata.txt -newermt "$CUTOFF" 2>/dev/null \
    | while read -r f; do printf 'M\t%s\n' "$(dirname "$f")"; done
fi
"""

# Phase 2, after ROOTS=(...) GLOBS=(...), then `probe key dir lo hi` lines and
# `wait`.  Prints P key dir out ended seeds, and S out kb once per output dir
# (du in the background, DU_S s each: ~20 s per 8 GB GPFS ensemble).  out = dir if it
# holds run_metadata.txt; else the <stamp> child whose slurm_job_id= is key;
# else the newest id-less stamp in [lo, hi]; else none if dir has stamps, dir
# itself if it has none.  Then output_directory= if set; symlinks resolved.
PROBE_SH = r"""
declare -A sized
big=" "; for r in "${ROOTS[@]}" "$HOME"; do big="$big$(readlink -f "$r") "; done
probe() {
  key=$1; d=${2%/}; lo=$3; hi=$4
  if [ ! -d "$d" ]; then printf 'P\t%s\t%s\t\t0\t\n' "$key" "$d"; return; fi
  out=$(readlink -f "$d")
  if [ ! -f "$out/run_metadata.txt" ]; then
    stamps=$(ls -1d "$d"/*/ 2>/dev/null | sed 's#/$##' \
             | grep -E '/[0-9]{4}-[0-9]{2}-[0-9]{2}@[0-9]{2}\.[0-9]{2}\.[0-9]{2}$' | sort -r)
    pick=
    for c in $stamps; do
      id=$(grep -m1 '^slurm_job_id=' "$c/run_metadata.txt" 2>/dev/null | cut -d= -f2)
      [ "$id" = "$key" ] && { pick=$c; break; }
      n=${c##*/}
      [ -z "$id" ] && [ -z "$pick" ] && [[ ! "$n" < "$lo" && ! "$n" > "$hi" ]] && pick=$c
    done
    [ -n "$stamps" ] && out=$([ -n "$pick" ] && readlink -f "$pick")
  fi
  if [ -z "$out" ]; then printf 'P\t%s\t%s\t\t0\t\n' "$key" "$d"; return; fi
  od=$(grep -m1 '^output_directory=' "$out/run_metadata.txt" 2>/dev/null | cut -d= -f2-)
  [ -n "$od" ] && [ -d "$od" ] && out=$(readlink -f "$od")
  ended=0; grep -q '^end=' "$out/run_metadata.txt" 2>/dev/null && ended=1
  seeds=
  for g in "${GLOBS[@]}"; do
    n=$(compgen -G "$out/$g" | wc -l)
    [ "$n" -gt 0 ] && seeds="$seeds$g=$n;"
  done
  printf 'P\t%s\t%s\t%s\t%s\t%s\n' "$key" "$d" "$out" "$ended" "$seeds"
  if [ -z "${sized[$out]}" ] && [[ "$big" != *" $out "* ]]; then
    sized[$out]=1
    (printf 'S\t%s\t%s\n' "$out" "$(timeout "$DU_S" du -sk "$out" 2>/dev/null | cut -f1)") &
  fi
}
"""


def load_config(start=None):
    d = Path(start or Path.cwd()).resolve()
    for p in [d, *d.parents]:
        if (p/CONFIG_NAME).is_file():
            return tomllib.loads((p/CONFIG_NAME).read_text()), p
    raise SystemExit(f"Error: no {CONFIG_NAME} in {d} or any parent")


def host_paths(cfg, host):
    if host not in cfg.get("paths", {}):
        raise SystemExit(f"Error: [paths.{host}] missing from {CONFIG_NAME}; "
                         f"expected keys project and cluster")
    return {k: Path(v).expanduser() for k, v in cfg["paths"][host].items()}


def this_host():
    return subprocess.run(["hostname", "-s"], capture_output=True, text=True).stdout.strip()


def read_state(show):
    f = show/STATE_NAME
    return json.loads(f.read_text()) if f.is_file() else {}


def cutoff(state, since, now):
    """--since, else the last recorded /morning, else 09:30 of the last weekday."""
    if since:
        dt = datetime.fromisoformat(since)
        return dt if dt.tzinfo else dt.replace(tzinfo=now.tzinfo)
    if state.get("last_run"):
        return datetime.fromisoformat(state["last_run"])
    d = now.date() - timedelta(days=1)
    while d.weekday() >= 5:
        d -= timedelta(days=1)
    return datetime.combine(d, MEETING_TIME, now.tzinfo)


def remote_argv(alias, login_shell):
    """Script on stdin, so no quoting layer between here and the remote bash."""
    return ["ssh", "-o", "BatchMode=yes", "-o", "ConnectTimeout=10", alias,
            "bash -l -s" if login_shell else "bash -s"]


def run_remote(argv, script, deadline):
    """(stdout, error or None); on the deadline the partial stdout is kept."""
    left = deadline - time.monotonic()
    if left <= 0:
        return "", "deadline reached before this phase started"
    try:
        p = subprocess.run(argv, input=script, capture_output=True, text=True, timeout=left)
    except subprocess.TimeoutExpired as e:
        out = e.stdout.decode() if isinstance(e.stdout, bytes) else (e.stdout or "")
        return out, "cut off at the scan deadline"
    return p.stdout, (None if p.returncode == 0 else
                      f"exit {p.returncode}: {p.stderr.strip()[-300:]}")


def bash_array(name, items):
    return f"{name}=({' '.join(shlex.quote(str(x)) for x in items)})\n"


def slurm_time(s):
    return None if s in ("", "Unknown", "None", "N/A") else s


def secs_hms(s):
    d, s = divmod(int(s), 86400)
    return (f"{d}-" if d else "") + f"{s//3600:02d}:{s%3600//60:02d}:{s%60:02d}"


def run_name(path, roots):
    """Job name of a run directory: strip <stamp> and runs/ levels, never a root."""
    p = Path(path)
    while (STAMP.match(p.name) or p.name == "runs") and str(p.parent) not in roots:
        p = p.parent
    return p.name


def parse_list(text, alias, roots, since_dt):
    jobs, procs = [], {}
    for line in text.splitlines():
        tag, _, rest = line.partition("\t")
        f = rest.split("\t")
        if tag == "H":
            cols = [c.strip() for c in rest.split("|")]
            if len(cols) != len(HISTORY_FIELDS) or cols[0] == "End" or not cols[2]:
                continue
            j = dict(zip(HISTORY_FIELDS, cols))
            j["state"] = j["state"].split()[0] if j["state"] else ""
            j["end"], j["start"] = slurm_time(j["end"]), slurm_time(j["start"])
            if j["end"] and (datetime.fromisoformat(j["end"]).replace(tzinfo=since_dt.tzinfo)
                             < since_dt):
                continue
            jobs.append({**j, "source": "sacct", "dir": j["workdir"]})
        elif tag == "Q":
            cols = rest.split("|")
            if len(cols) == len(QUEUE_FIELDS):
                j = dict(zip(QUEUE_FIELDS, cols))
                jobs.append({**j, "start": slurm_time(j["start"]), "end": None,
                             "source": "squeue", "dir": j["workdir"]})
        elif tag == "C" and len(f) == 4 and not SHELLS.match(f[3].split(" ")[0]):
            g = procs.setdefault(f[2], new_proc(f[0], f[2], alias, roots))
            g["n_processes"] += 1
            g["etimes"] = max(g["etimes"], int(f[1]))
            g["command"] = g["command"] or f[3]
        elif tag == "D" and len(f) == 2:
            procs.setdefault(f[1], new_proc(f[0], f[1], alias, roots))
        elif tag == "M" and rest:
            jobs.append({"id": f"meta{len(jobs)}", "name": run_name(rest, roots),
                         "state": "", "start": None, "end": None, "elapsed": "",
                         "nodes": alias, "source": "run_metadata", "dir": rest})
    for g in procs.values():
        g["elapsed"] = secs_hms(g.pop("etimes")) if g["n_processes"] else ""
    return jobs + list(procs.values())


def new_proc(pid, d, alias, roots):
    return {"id": f"pid{pid}", "name": run_name(d, roots), "state": "RUNNING",
            "start": None, "end": None, "nodes": alias, "source": "process", "dir": d,
            "n_processes": 0, "etimes": 0, "command": ""}


def parse_probe(text):
    out, kb = {}, {}
    for line in text.splitlines():
        f = line.split("\t")
        if len(f) == 3 and f[0] == "S" and f[2].isdigit():
            kb[f[1]] = int(f[2])
        elif len(f) == 6 and f[0] == "P":
            _, key, _, o, ended, seeds = f
            out[key] = {"out": o or None, "ended": ended == "1",
                        "seeds": {s.split("=")[0]: int(s.split("=")[1])
                                  for s in seeds.split(";") if "=" in s}}
    for p in out.values():
        p["mb"] = round(kb[p["out"]]/1024, 1) if p["out"] in kb else None
    return out


def stamp_window(j):
    """[lo, hi] in <stamp> spelling: a job's own dated outputs start after it does."""
    fmt, slack = "%Y-%m-%d@%H.%M.%S", timedelta(seconds=60)
    if j.get("elapsed") == "00:00:00" and j.get("end"):
        return "", "0"
    lo =(datetime.fromisoformat(j["start"]) - slack).strftime(fmt) if j.get("start") else ""
    hi = (datetime.fromisoformat(j["end"]) + slack).strftime(fmt) if j.get("end") else "9999"
    return lo, hi


def merge_by_output(jobs):
    """One workstation run seen by squeue, its processes and its metadata stays
    one record: the scheduler's wins, then the process group, then metadata."""
    rank = {"squeue": 0, "process": 1, "run_metadata": 2}
    best = {}
    for j in sorted(jobs, key=lambda j: rank[j["source"]]):
        k = j.get("out") or j["dir"]
        if k not in best:
            best[k] = j
            continue
        b = best[k]
        b.setdefault("also_seen_as", []).append(f'{j["source"]} {j["id"]}')
        for key in ("n_processes", "command", "elapsed"):
            if j.get(key) and not b.get(key):
                b[key] = j[key]
    return list(best.values())


def status(j):
    if j["source"] in ("squeue", "process") or (j["source"] == "sacct" and not j["end"]):
        return "IN PROGRESS"
    if j["source"] == "sacct":
        return "FINISHED" if j["state"] == "COMPLETED" else "DIED?"
    return "FINISHED" if j.get("ended") else "DIED?"


def scan_remote(rem, globs, since, deadline):
    alias = rem["alias"]
    roots = [r.rstrip("/") for r in rem.get("roots", [])]
    history = rem.get("history", "").format(since=since)
    head = (bash_array("ROOTS", roots) + f"CUTOFF={shlex.quote(since.replace('T', ' '))}\n"
            f"HISTORY={shlex.quote(history)}\nQUEUE={int(bool(rem.get('queue')) and not history)}\n"
            f"PROCS={int(not history)}\n")
    t0 = time.monotonic()
    argv = remote_argv(alias, rem.get("login_shell", False))
    text, err = run_remote(argv, head + LIST_SH, deadline)
    jobs = parse_list(text, alias, roots, datetime.fromisoformat(since).astimezone())
    probes = {}
    if jobs and not err:
        calls = "".join(f"probe {shlex.join([j['id'], j['dir'], *stamp_window(j)])}\n"
                        for j in jobs)
        du_s = int(min(60, max(1, deadline - time.monotonic() - 15)))
        text, err = run_remote(argv, bash_array("ROOTS", roots) + bash_array("GLOBS", globs)
                               + f"DU_S={du_s}\n" + PROBE_SH + calls + "wait\n", deadline)
        probes = parse_probe(text)
    for j in jobs:
        j["host"] = alias
        j.update(probes.get(j["id"], {"out": None, "ended": None, "seeds": {}, "mb": None}))
    if not history:
        jobs = merge_by_output(jobs)
    for j in jobs:
        j["status"] = status(j)
    return {"alias": alias, "jobs": jobs, "error": err,
            "wall_s": round(time.monotonic() - t0, 1)}


def existing(p):
    p = Path(p)
    while not p.exists():
        p = p.parent
    return p


def cmd_scan(args):
    cfg, root = load_config(args.project)
    host = this_host()
    paths = host_paths(cfg, host)
    show = paths["project"]/"show"
    now = datetime.now().astimezone()
    state = read_state(show)
    since = cutoff(state, args.since, now).strftime("%Y-%m-%dT%H:%M:%S")
    globs = list(dict.fromkeys(t["complete_glob"] for t in cfg.get("ensemble", [])
                               if t.get("complete_glob")))
    remotes = cfg.get("remote", [])
    t0 = time.monotonic()
    with ThreadPoolExecutor(max_workers=max(1, len(remotes))) as ex:
        results = list(ex.map(lambda r: scan_remote(r, globs, since, t0 + args.deadline),
                              remotes))
    wall = round(time.monotonic() - t0, 1)
    plotted = state.get("ensembles", {})
    for r in results:
        for j in r["jobs"]:
            p = plotted.get(j["name"], {})
            j["plotted"] = p.get("plotted")
            j["plotted_in_progress"] = bool(p.get("in_progress") or p.get("unfinished"))
    issues = [f'{r["alias"]}: {r["error"]}' for r in results if r["error"]]
    if wall >= args.deadline:
        issues.append(f"scan used the full {args.deadline:.0f} s deadline")
    report = {"host": host, "project_root": str(root), "cutoff": since,
              "scanned_at": now.isoformat(timespec="seconds"), "wall_s": wall,
              "free_gb": round(shutil.disk_usage(existing(paths["cluster"])).free/1024**3, 1),
              "hosts": {r["alias"]: r["wall_s"] for r in results},
              "jobs": [j for r in results for j in r["jobs"]], "issues": issues}
    if show.is_dir():
        (show/SCAN_NAME).write_text(json.dumps(report, indent=1) + "\n")
    if args.json:
        print(json.dumps(report, indent=1))
    else:
        print_table(report)


def print_table(rep):
    print(f'cutoff {rep["cutoff"]}, scanned {rep["scanned_at"]} from {rep["host"]} '
          f'in {rep["wall_s"]} s; local free {rep["free_gb"]} GB')
    for group in ("IN PROGRESS", "FINISHED", "DIED?"):
        js = sorted((j for j in rep["jobs"] if j["status"] == group),
                    key=lambda j: (j["host"], j["name"]))
        print(f"\n{group} ({len(js)})")
        for j in js:
            seeds = " ".join(f"{g}={n}" for g, n in j["seeds"].items()) or "-"
            mb = "-" if j["mb"] is None else f'{j["mb"]:.0f} MB'
            end = {True: "end=", False: "no end=", None: "?"}[j["ended"]]
            print(f'  {j["host"]:<9} {j["id"]:<9} {j["name"][:44]:<44} {j["state"][:10]:<10} '
                  f'{(j["end"] or j["start"] or "")[:19]:<19} {j["elapsed"]:>11}  {end:<7} '
                  f'{seeds}  {mb}')
            if j["out"]:
                print(f'{"":13}-> {j["out"]}')
    print("\nwall s per host: " + ", ".join(f"{a} {s}" for a, s in rep["hosts"].items()))
    for i in rep["issues"]:
        print("ISSUE: " + i)


def rsync_size_mb(src, excludes):
    cmd = (["rsync", "-a", "--dry-run", "--stats"]
           + [x for e in excludes for x in ("--exclude", e)] + [src, "/nonexistent-morning/"])
    out = subprocess.run(cmd, capture_output=True, text=True, check=True).stdout
    return int(re.search(r"Total file size: ([\d,]+) bytes", out).group(1).replace(",", ""))/2**20


def check_source(dest, source):
    """None if dest may be written: absent, or fetched before from this source."""
    if not dest.exists():
        return None
    f = dest/SOURCE_NAME
    have = f.read_text().splitlines()[0].removeprefix("source=") if f.is_file() else None
    if have == source:
        return None
    return (f"Error: local_name; {dest} exists from {have or 'an unrecorded source'}, "
            f"expected {source} or a new name such as <name>-rerun-<job id>")


def space_problem(free_gb, mb, floor):
    left = free_gb - mb/1024
    return None if left >= floor else (
        f"Error: free_gb_floor; pulling {mb:.0f} MB would leave {left:.1f} GB free, "
        f"expected at least {floor} GB")


def cmd_fetch(args):
    cfg, _ = load_config(args.project)
    tr = cfg["transfer"]
    dest = host_paths(cfg, this_host())["cluster"]/args.local_name
    source = f"{args.host}:{args.remote_dir.rstrip('/')}"
    problem = check_source(dest, source)
    if problem:
        raise SystemExit(problem)
    excludes = [] if args.traj else list(dict.fromkeys(
        p for t in cfg.get("ensemble", []) for p in t.get("never", [])))
    mb = rsync_size_mb(source + "/", excludes)
    cap = float("inf") if args.traj else float(tr["max_mb_per_run"])
    if mb > cap:
        excludes += tr.get("optional", [])
        mb = rsync_size_mb(source + "/", excludes)
    if mb > cap:
        raise SystemExit(f"Error: max_mb_per_run; {source} is {mb:.0f} MB after dropping "
                         f"{excludes}, expected at most {cap:.0f} MB (reduce it remotely)")
    problem = space_problem(shutil.disk_usage(existing(dest)).free/1024**3, mb,
                            tr["free_gb_floor"])
    if problem:
        raise SystemExit(problem)
    cmd = (["rsync", "-a", "--partial", "--stats"]
           + [x for e in excludes for x in ("--exclude", e)] + [source + "/", f"{dest}/"])
    print(json.dumps({"dest": str(dest), "mb": round(mb, 1), "dropped": excludes,
                      "cmd": shlex.join(cmd)}))
    if args.dry_run:
        return
    dest.mkdir(parents=True, exist_ok=True)
    subprocess.run(cmd, check=True)
    (dest/SOURCE_NAME).write_text(f"source={source}\njob={args.job or ''}\n"
                                  f"fetched={datetime.now().astimezone().isoformat()}\n")


def archive_show(show, oldshow, today):
    """Move numbered files and 0-README.md; todo, notes, prompt and dotfiles stay."""
    movable = [f for f in show.iterdir() if f.is_file() and NUMBERED.match(f.name)]
    if not movable:
        return None
    dest, n = oldshow/today, 2
    while dest.exists():
        dest, n = oldshow/f"{today}-{n}", n + 1
    dest.mkdir(parents=True)
    for f in movable:
        shutil.move(str(f), str(dest/f.name))
    return dest


def cmd_archive(args):
    cfg, _ = load_config(args.project)
    p = host_paths(cfg, this_host())["project"]
    dest = archive_show(p/"show", p/"oldshow", datetime.now().strftime("%Y-%m-%d"))
    print(dest or "show/ held nothing numbered; nothing archived")


def record_done(state, finished, in_progress, host, now):
    """A plain record replaces an in-progress one, clearing the flag."""
    state["last_run"] = now
    ens = state.setdefault("ensembles", {})
    for name in finished:
        ens[name] = {"plotted": now, "host": host}
    for name in in_progress:
        ens[name] = {"plotted": now, "host": host, "in_progress": True}
    return state


def cmd_done(args):
    cfg, _ = load_config(args.project)
    show = host_paths(cfg, this_host())["project"]/"show"
    now = datetime.now().astimezone().isoformat()
    state = record_done(read_state(show), args.ensembles, args.in_progress, args.host, now)
    (show/STATE_NAME).write_text(json.dumps(state, indent=2, sort_keys=True) + "\n")
    print(f"{show/STATE_NAME}: last_run={now}, +{len(args.ensembles)} finished, "
          f"+{len(args.in_progress)} in progress")


ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
ap.add_argument("--project", help="directory to search upward for " + CONFIG_NAME)
sub = ap.add_subparsers(dest="cmd", required=True)
s = sub.add_parser("scan", help="list in-progress jobs and jobs ended since the cutoff")
s.add_argument("--since", help="ISO date or datetime overriding the cutoff")
s.add_argument("--deadline", type=float, default=DEADLINE_S, help="seconds, all remotes")
s.add_argument("--json", action="store_true")
s.set_defaults(func=cmd_scan)
s = sub.add_parser("fetch", help="rsync one output directory into the cluster mirror")
s.add_argument("host")
s.add_argument("remote_dir")
s.add_argument("local_name")
s.add_argument("--job", help="job id, recorded in " + SOURCE_NAME)
s.add_argument("--traj", action="store_true", help="lift the cap and the never list")
s.add_argument("--dry-run", action="store_true")
s.set_defaults(func=cmd_fetch)
s = sub.add_parser("archive", help="move numbered show/ files to oldshow/<date>")
s.set_defaults(func=cmd_archive)
s = sub.add_parser("done", help="record the invocation and what was plotted")
s.add_argument("ensembles", nargs="*")
s.add_argument("--in-progress", "--unfinished", action="append", default=[],
               metavar="ENSEMBLE", help="plotted before it finished")
s.add_argument("--host", default="")
s.set_defaults(func=cmd_done)

if __name__ == "__main__":
    a = ap.parse_args()
    a.func(a)
