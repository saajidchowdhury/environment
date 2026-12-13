"""Tests for morning.py.  Run: python3 -m pytest test_morning.py -q

The remote scripts run locally (`bash -s` in place of ssh) on a fake job tree.
"""

import json
import os
import subprocess
import time
from datetime import datetime, timedelta, timezone

import pytest

import morning as m

TZ = timezone(timedelta(hours=-5))
SINCE = "2026-12-04T10:00:00"


@pytest.fixture
def local(monkeypatch):
    monkeypatch.setattr(m, "remote_argv", lambda alias, login: ["bash", "-s"])


def suc_row(end, name, jid, state, start, elapsed, workdir):
    return "|".join([end, name, jid, "long-96core", state, start, elapsed, "96", "dn001",
                     start, workdir])


def make_run(d, job_id=None, ended=True, seeds=2, outside=None):
    """A run directory as run.sh leaves it; with `outside`, the stamp is a symlink."""
    real = outside or d
    (real/"runs").mkdir(parents=True)
    for k in range(seeds):
        (real/"runs"/f"run_{k + 1:05d}_params.json").write_text("{}")
    meta = [f"slurm_job_id={job_id}"] if job_id else []
    meta += [f"output_directory={real}"] + (["end=2026-12-05T01:00:00-05:00"] if ended else [])
    (real/"run_metadata.txt").write_text("\n".join(meta) + "\n")
    if outside:
        d.parent.mkdir(parents=True, exist_ok=True)
        d.symlink_to(outside)


def test_cutoff_since_then_last_run_then_last_weekday_meeting():
    mon = datetime(2026, 12, 7, 11, tzinfo=TZ)
    assert m.cutoff({}, None, mon) == datetime(2026, 12, 4, 9, 30, tzinfo=TZ)
    ran = datetime(2026, 12, 6, 16, tzinfo=TZ)
    assert m.cutoff({"last_run": ran.isoformat()}, None, mon) == ran
    assert m.cutoff({"last_run": ran.isoformat()}, "2026-12-01", mon) == datetime(
        2026, 12, 1, tzinfo=TZ)


def test_sacct_rows_window_and_state():
    rows = ["H\tEnd|JobName|JobID|Partition|State|Start|Elapsed|CPUs|NodeList|Submit|WorkDir",
            "H\t" + suc_row("Unknown", "run-a", "1", "RUNNING", "2026-12-07T05:00:00", "01:00:00", "/w/a"),
            "H\t" + suc_row("2026-12-05T01:00:00", "run-b", "2", "CANCELLED by 112", "2026-12-04T20:00:00", "05:00:00", "/w/b"),
            "H\t" + suc_row("2026-12-03T01:00:00", "old", "3", "COMPLETED", "2026-12-02T20:00:00", "05:00:00", "/w/c")]
    since = datetime.fromisoformat(SINCE).replace(tzinfo=TZ)
    jobs = m.parse_list("\n".join(rows), "milan", [], since)
    assert [(j["id"], j["state"], m.status(j)) for j in jobs] == [
        ("1", "RUNNING", "IN PROGRESS"), ("2", "CANCELLED", "DIED?")]


def test_history_host_pairs_each_job_with_its_own_output(tmp_path, local):
    home, scratch = tmp_path/"home", tmp_path/"scratch"
    make_run(home/"ens"/"2026-12-05@00.00.00", job_id=11,
             outside=scratch/"ens"/"2026-12-05@00.00.00")
    make_run(home/"red"/"2026-12-05@03.00.10", ended=False, seeds=0)
    make_run(home/"red"/"2026-12-06@03.00.10", ended=False, seeds=0)
    hist = tmp_path/"suc.txt"
    hist.write_text("\n".join([
        "End|JobName|JobID|Partition|State|Start|Elapsed|CPUs|NodeList|Submit|WorkDir",
        suc_row("2026-12-05T06:00:00", "ens", "11", "COMPLETED", "2026-12-04T23:59:30", "06:00:30", str(home/"ens")),
        suc_row("2026-12-04T23:00:00", "ens", "10", "CANCELLED", "2026-12-04T23:00:00", "00:00:00", str(home/"ens")),
        suc_row("2026-12-05T03:01:00", "red", "12", "COMPLETED", "2026-12-05T03:00:00", "00:01:00", str(home/"red"))]) + "\n")
    r = m.scan_remote({"alias": "milan", "roots": [str(home)], "history": f"cat {hist} #{{since}}"},
                      ["runs/*_params.json"], SINCE, time.monotonic() + 30)
    by = {j["id"]: j for j in r["jobs"]}
    assert r["error"] is None
    assert by["11"]["out"] == str(scratch/"ens"/"2026-12-05@00.00.00")
    assert by["11"]["ended"] and by["11"]["seeds"] == {"runs/*_params.json": 2}
    assert by["11"]["mb"] is not None and by["11"]["status"] == "FINISHED"
    assert by["10"]["out"] is None and by["10"]["status"] == "DIED?"
    assert by["12"]["out"] == str(home/"red"/"2026-12-05@03.00.10")


def test_workstation_finds_live_process_and_finished_metadata(tmp_path, local):
    root = tmp_path/"root"
    make_run(root/"live"/"2026-12-07@09.00.00", ended=False)
    make_run(root/"done"/"2026-12-05@09.00.00")
    make_run(root/"died"/"2026-12-05@10.00.00", ended=False)
    p = subprocess.Popen(["sleep", "30"], cwd=root/"live")
    (root/"live"/"p.pid").write_text(f"{p.pid}\n")
    try:
        r = m.scan_remote({"alias": "gibbs", "roots": [str(root)], "queue": ""},
                          ["runs/*_params.json"], SINCE, time.monotonic() + 30)
    finally:
        p.kill()
    by = {j["name"]: j for j in r["jobs"]}
    assert sorted(by) == ["died", "done", "live"]
    assert by["live"]["status"] == "IN PROGRESS" and by["live"]["n_processes"] == 1
    assert "run_metadata" in by["live"]["also_seen_as"][0]
    assert by["done"]["status"] == "FINISHED" and by["died"]["status"] == "DIED?"


def test_deadline_cuts_a_slow_host_and_keeps_its_partial_output(local):
    t0 = time.monotonic()
    r = m.scan_remote({"alias": "slow", "roots": [],
                       "history": "echo '" + suc_row("Unknown", "x", "7", "RUNNING", "2026-12-07T05:00:00",
                                                     "1:00", "/nonexistent") + "'; sleep 20 #{since}"},
                      [], SINCE, time.monotonic() + 1.5)
    assert time.monotonic() - t0 < 5
    assert "cut off" in r["error"]
    assert [j["id"] for j in r["jobs"]] == ["7"]


def test_archive_moves_numbered_files_only(tmp_path):
    show, old = tmp_path/"show", tmp_path/"oldshow"
    show.mkdir()
    keep = ["todo.txt", "notes.txt", "prompt.txt", m.STATE_NAME, m.SCAN_NAME]
    move = ["0-README.md", "1-x-dashboard.py", "1a-x-dashboard.png", "12b-x-y.png"]
    for f in keep + move:
        (show/f).write_text(f)
    assert m.archive_show(show, old, "2026-12-07") == old/"2026-12-07"
    assert sorted(os.listdir(show)) == sorted(keep)
    assert sorted(os.listdir(old/"2026-12-07")) == sorted(move)
    (show/"1-z.py").write_text("")
    assert m.archive_show(show, old, "2026-12-07") == old/"2026-12-07-2"


def test_done_in_progress_flag_is_cleared_by_a_plain_record():
    s = m.record_done({}, [], ["ens"], "milan", "t1")
    assert s["ensembles"]["ens"]["in_progress"] and s["last_run"] == "t1"
    s = m.record_done(s, ["ens"], [], "milan", "t2")
    assert "in_progress" not in s["ensembles"]["ens"]


def test_fetch_guards(tmp_path):
    dest = tmp_path/"ens"
    assert m.check_source(dest, "milan:/a") is None
    dest.mkdir()
    assert "unrecorded" in m.check_source(dest, "milan:/a")
    (dest/m.SOURCE_NAME).write_text("source=milan:/a\njob=1\n")
    assert m.check_source(dest, "milan:/a") is None
    assert m.check_source(dest, "milan:/b").startswith("Error: local_name")
    assert m.space_problem(25.0, 1024, 20) is None
    assert m.space_problem(20.5, 1024, 20).startswith("Error: free_gb_floor")
