---
name: morning
description: Build the morning research update for the advisor. Lists every job in progress or finished since the last update on milan, debroglie and gibbs, downloads the project's runs (in-progress ones too, labelled), plots this project's canonical dashboards into show/ with numbered filenames and the script that made each one, and writes 0-README.md. Use when the user types /morning, or asks for a morning update, an advisor update, or to pull and plot recent results.
---

# Morning research update

Produces `show/`: `0-README.md`, then numbered pairs `<n>-<ensemble>-<slug>.py`
and `<n>a-<ensemble>-<slug>.png`. The `.py` carries the bare number, the `.png`
carries the `a`. Each `.py` regenerates exactly one `.png` and nothing else.

Everything project-specific lives in `.morning.toml` at the project root.
`morning.py` in this skill directory does the deterministic mechanics; you do
the judgment.

**Runs unattended: ask the user nothing between invocation and the final chat
report.** Every choice below has a default; take it and state it in
`0-README.md`. Something that cannot proceed without the user is not asked
mid-run: skip it, finish everything else, and list it in the final report.

## Flags

`--dry-run` scan and plan only, transfer nothing. `--since <date>` override the
cutoff. `--traj <ensemble>` lift the size cap and the `never` list for that one
ensemble. Multiple `--traj` allowed. `--no-archive` leave `show/` in place.

## Steps

### 0. Read the project handoff

Before scanning, read the project's handoff document: the file named by
`handoff_doc` in `.morning.toml`, else `HANDOFF.md` at the project root
(find it case-insensitively). It holds the run inventory, open decisions,
statistics traps and environment notes that the later steps depend on: which
jobs are expected, which comparisons were left open, and which caveats apply.
If it is long, read its table of contents, its in-progress and open-decision
sections, and the traps sections in full, then the sections for the ensembles
the scan turns up. If there is no handoff document, say so in `0-README.md`
and carry on.

### 1. Scan

```
python3 ~/.claude/skills/morning/morning.py scan          # table
python3 ~/.claude/skills/morning/morning.py scan --json   # same data
```

Run it from the project directory. It resolves `hostname -s` against
`[paths.*]`, takes the cutoff (`--since`, else the recorded last invocation,
else 09:30 of the last weekday) and lists **every job** of yours, whatever
project it belongs to, that is in progress or ended since the cutoff:

- remotes with `history` (milan): `suc -p -S <cutoff>` (sacct), running and
  pending jobs included;
- remotes with only `queue` (debroglie): `squeue`, plus the two checks below;
- other remotes (gibbs): live `p.pid` files and processes whose working
  directory is under a root, plus every `run_metadata.txt` under a root (depth
  4) changed since the cutoff.

Each job is then probed for its own output directory (the `<stamp>` whose
`run_metadata.txt` has its `slurm_job_id=`, else the id-less stamp inside its
run window; symlinks resolved), whether it has an `end=` line, finished seeds
per `[[ensemble]]` `complete_glob`, and size. Jobs are grouped **IN PROGRESS**,
**FINISHED** (COMPLETED, or `end=`), **DIED?** (any other end state, or no
`end=` and no live process). The report is also saved to
`show/.morning-scan.json`.

All remotes run in parallel under one 120 s deadline (`--deadline`); a remote
that misses it keeps what it printed. A few seconds is normal (2026-12-07:
milan 4.7 s for 2 jobs, 17 s for 22, 62 s for 68 when `du` sizes big GPFS
ensembles).

**Then check it by hand**, every time: `ssh milan 'bash -lc "suc -p -S
<cutoff>; squeue -u saachowdhury"'`, `squeue` on debroglie, and `ps` / `find
-newermt` on gibbs and debroglie. Compare job by job. If the scan printed an
`ISSUE:` line, used the full deadline, or missed or invented a job (false
negative or false positive), append the case to `ISSUES.md` in this skill
directory with the date, name it in `0-README.md` under **Scan issues** and in
the chat report, and carry on with the hand-made list. Network failures you
cannot control are reported, not logged as issues.

If `paths.<host>` is missing the run stops and names the host. End there and
report in chat the `[paths.<host>]` section to add (project root and cluster
mirror); do not guess the paths.

### 2. Decide

The scan makes no judgment about projects. Go through every job it listed and
decide, from its name, job directory, `MODEL.txt` and submit script (the
`[relevance]` name patterns are a guide), which belong in this project's
`show/`. A job for another project, a reducer, a smoke test or a replay you
choose not to show is listed in `0-README.md` under **Not shown** with the
reason, and in the chat report.

**In-progress runs of this project are plotted** (user, 2026-12-07) whenever
they have finished seeds, with the label everywhere: the figure title starts
with "IN PROGRESS" and gives seeds so far and the reach, `0-README.md` marks it
in **New** and **Headline** and lists it under **In progress**, and the chat
report says it. A job has finished only if it is FINISHED in the scan *and* its
output has `end=` (engines that write one). Record it with `done --in-progress`
(step 7). Once it finishes, plot it again normally.

A job whose name was plotted before (`plotted` in the scan) is plotted again only
if it is a new job (a rerun: give it the local name `<name>-rerun-<job id>`) or
was plotted while in progress (`plotted_in_progress`).

DIED? jobs are reported with their state and what you found. A job from an
engine the config does not describe yet is a prompt to add an `[[ensemble]]`
type, not to ignore it.

If nothing qualifies (no finished seeds anywhere): leave `show/` untouched,
write nothing, report in chat what was scanned and why nothing qualified. Do
not archive. Do not record the invocation. Stop here.

### 3. Fetch

```
python3 ~/.claude/skills/morning/morning.py fetch <host> <output dir> <local name> \
    --job <id> [--traj] [--dry-run]
```

Into `<cluster mirror>/<local name>`, excluding every `[[ensemble]]` `never`
pattern; over `[transfer] max_mb_per_run` it also drops `optional`, and still
over, it refuses (reduce remotely, step 3a). It refuses to go below
`free_gb_floor`. It writes `.morning-source` in the local directory and will
only refresh a directory fetched before from the same `host:path` (in-progress
runs fetched again); an existing directory from anywhere else is refused, so
pick another local name. It prints JSON with `dropped`: carry it into
`0-README.md`. Fetch time does not count toward the scan's deadline.

### 3a. Remote reduction

When `.morning.toml` has a `[reduce]` table and the ensembles are too big to
pull, reduce them where they live and pull only the products:

1. Edit the local `reduce.local_dir/<reduce.submit>` so it reduces exactly
   the ensembles chosen in step 2. Check the reducer's limits (its notes
   in the config say which) against the longest reach before submitting.
2. Copy it over `reduce.remote_dir/<reduce.submit>` with `scp`, through
   `reduce.copy_via`. **This one overwrite is pre-authorized by the user
   (2026-10-18): do not ask.** The dated output directory keeps a copy of every
   earlier submit script, so nothing is lost. The authorization covers only the
   exact remote paths in `reduce.overwrite_ok`. Overwriting anything else that
   exists remotely, the reducer itself included, still needs the user's
   confirmation (`CLAUDE.md`), so skip that ensemble's reduction and report it
   instead of asking mid-run.
3. Check idle nodes, then `sbatch` it on `reduce.submit_host` in that
   directory, with a login shell (`bash -lc`). Wait for it to finish, check its
   out/err files and the reducer's per-ensemble summary lines, and `rsync` the
   new dated directory and its out/err files into the local mirror
   `reduce.local_mirror`.
4. Report the job ID, node, wall time, and the hashes of the reducer and the
   submit script in `0-README.md`.

### 4. Plot

For each ensemble you chose in step 2, for each `[[ensemble.figure]]` of its type in config
order, write `<n>-<ensemble>-<slug>.py` from `dashboard_template.py` and run it.
Scripts are self-contained: plotting code is copied in, never imported from the
project plotter. Number across ensembles continuously, newest ensemble first,
canonical order within an ensemble, delta plots last.

Archive first, unless `--no-archive`:

```
python3 ~/.claude/skills/morning/morning.py archive
```

This moves numbered files and `0-README.md` to `oldshow/<date>` (suffixed `-2`
for a second run the same day) and **leaves `todo.txt`, `notes.txt`, `prompt.*`
and dotfiles in place**. It never deletes. If the user already archived by hand it reports that
and does nothing.

Each generated script must produce one PNG. Run it and confirm one PNG appeared;
a script whose `.png` is missing is a failure to fix, not to report around.

### 5. Delta plots

Last, and drawn by default: **do not ask which to draw.** Draw every comparison
you can justify given what is new. For each new ensemble, include:

- its nearest single-variable counterpart (usually the news),
- any other earlier ensemble that differs from it in only one variable (for
  example, two different baselines for one initial-state test),
- the comparison the previous `0-README.md` set up and left open, even when it
  is not single-variable. An example: a run with more seeds or a longer reach
  that redoes an earlier multi-variable delta.

Skip a comparison only when no common window or no shared observable exists,
and say in `0-README.md` why it was skipped. For each delta, establish which
variable actually moved by diffing hashes and run scripts. In the figure title
and the README, label each one single-variable or not; if it is not, list what
else differs. If the two ensembles share seeds bitwise, say that the delta is
not independent of the earlier one.

Each delta is its own `<n>-<ensemble>-delta-vs-<job id>.py` / `<n>a-...png`
pair. Number them after all the dashboards: single-variable deltas first, then
the rest, each group in ensemble order. Each script is real plotting code, not
a plotter wrapper: it reads the CSVs or reductions it needs and draws. Follow
the project's plotting style (`CLAUDE.md`).

### 6. 0-README.md

About a page. Sections:

- **New since `<cutoff>`** — each ensemble: scheduler and job ID, path, seeds,
  wall time, source file, what varied against the last one. Mark in-progress
  ones **IN PROGRESS** with seeds so far.
- **Headline** — the two to four numbers that changed, with denominators. Say
  which normalization each is (per complex, per simulated second) and what the
  comparable earlier number was.
- **Plots** — one line per numbered figure, deltas included, what it shows and what to look at.
- **In progress** — every IN PROGRESS job of this project: job ID, seeds so far,
  elapsed, expected completion, and which figures show it.
- **Not shown** — every other job the scan listed: DIED? ones with their state,
  and the jobs you judged to belong elsewhere, one line each with the reason.
- **Scan issues** — the scan's ISSUE lines and any job it got wrong (step 1).
- **Not downloaded** — every pattern in fetch's `dropped`, its size, where it still
  lives. State it even when only the trajectory sidecars were skipped.
- **Caveats** — the statistics traps from `HANDOFF.md` that bear on today's
  numbers, and any provisional cut the plots apply.

Brief and clear. No number without its denominator and its normalization.

### 7. Record

```
python3 ~/.claude/skills/morning/morning.py done --host <alias> <ensemble> [<ensemble> ...] \
    [--in-progress <ensemble>] ...
```

Stamps `last_run` (tomorrow's cutoff) and marks those ensembles plotted; the
scan shows that as `plotted` / `plotted_in_progress` on later jobs of the same
name. Record a rerun under its local name. An ensemble plotted before it
finished goes after `--in-progress` (repeat per name); recording it later as a
plain entry clears the flag.
Skip this on `--dry-run`.

## Rules

- In-progress runs are plotted, never unlabelled: "IN PROGRESS" in the title,
  the README and the chat report, recorded with `done --in-progress`.
- Every job the scan lists appears in the README: shown, in progress, or under
  **Not shown** with the reason.
- The scan is cut at 120 s. Longer, or wrong about any job, is an issue: log it
  in `ISSUES.md` here and in the README, then continue by hand.
- Never delete anything in `show/` or `oldshow/`; `archive` moves.
- `todo.txt` stays in `show/` always.
- Trailing state matters: if you did not run `done`, say so.
- No questions mid-run (see the top). Overwriting a remote path is
  pre-authorized only for `[reduce].overwrite_ok`; any other overwrite of an
  existing remote path is skipped and reported, never done unasked.
- A pulled ensemble that fails to plot is not recorded with `done`, so it
  comes up again tomorrow.

## Adding a project

Write a `.morning.toml` at its root: `[paths.<hostname>]` per machine,
`[[remote]]` per host to scan (with `history` on Slurm hosts), `[transfer]` caps,
an optional `[reduce]` table (`local_dir`, `submit`, `submit_host`, `copy_via`,
`remote_dir`, `local_mirror`, `overwrite_ok`) when ensembles are reduced remotely,
one `[[ensemble]]` per engine with its `complete_glob` (seed counting), `never`
list and `[[ensemble.figure]]` entries, and `[relevance]` with name patterns that
guide your step-2 judgment (the scan ignores it). Workstation `roots` bound the
process and `run_metadata.txt` search: use the user's whole area
(`/home/gibbs/Desktop/saajid`, `/home/debroglie/Desktop/Saajid`) so every job
is listed.
