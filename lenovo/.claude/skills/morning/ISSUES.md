# morning.py issues

One entry per case where `scan` used its full deadline or listed a job wrongly
(missed or invented). Date, project, what the scan said, what was true, fixed?

- **2026-12-07, molecular-ion (old morning.py, before the rewrite):** the milan root
  walk (`du` and globs over every directory under `/gpfs/scratch/saachowdhury` and
  `/gpfs/home/saachowdhury`) timed out at 600 s and again after >10 min at 1800 s.
  Fixed by the rewrite (Slurm first, probe only job directories): 4.7 s.
- **2026-12-07, rewrite, found in live checks and fixed the same day:** (1) cancelled
  attempts sharing a job directory showed the completed job's output and `end=`;
  now matched by `slurm_job_id=` or the job's run window. (2) 69.6 s for 22 jobs:
  `du` of one 7.8 GB ensemble takes ~20 s on GPFS and three jobs shared it; now
  one `du` per output, in parallel, timeout shrinking with the deadline (17 s).
  (3) `sed` block-buffered into the pipe, so a host cut at the deadline lost its
  job list; now `sed -u`.
- **Open, c60:** its gibbs `roots` are `c60-mcn` and `c60-mc` only, so a c60 scan
  lists 2 of the 13 gibbs runs since 2026-10-29. Widen to
  `/home/gibbs/Desktop/saajid` for the list-every-job rule (config change, not made).
- **Open, c60:** 62 s for 68 milan jobs since 2026-10-29 (sizes of large GPFS
  ensembles). Under the deadline; with `--deadline 40` it ends in 27 s and leaves 3
  sizes unknown. A longer window could need sizes dropped from the scan.
