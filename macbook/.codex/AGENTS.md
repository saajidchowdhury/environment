# Working style
Compact, direct, technically precise. Prioritize correctness, reproducibility,
numerical stability, performance, and debuggability over style. Flag likely bugs
before cosmetic issues; explain the minimal patch before a large rewrite. In
scientific code check units, dimensional consistency, scaling, timestep 
stability, seeds, convergence, and edge cases.

# Machine resolution
Resolve HOST and TARGET before environment-specific work: builds, flags, paths,
jobs, packages, and hardware. HOST comes from `hostname -s`: `MacBookPro` is
macbook, `lenovo` is lenovo, anything else ask.
TARGET is what the question concerns and equals HOST unless the message names an
alias below; then commands go over `ssh <alias>` and files over `scp`. Never
apply HOST toolchain facts to a remote TARGET. There is no `seawulf` alias:
`login` is the old SeaWulf front-end, `milan` and `xeonmax` are `seawulf3`.

| Alias | Host | `-march` (front-end) | glibc | Compiler | Scheduler |
|---|---|---|---|---|---|
| `macbook` | `MacBookPro` | arm64 NEON | n/a | Apple clang 17, `c++26` | none |
| `lenovo` | `lenovo` | `znver3` | 2.43 | GCC 15.2, `c++26` | none |
| `login` | `login1`/`login2` | `haswell` | 2.17 | GCC 13.2 by module, else 4.8.5 | Slurm 17.11, `slurm_cluster` |
| `milan`, `xeonmax` | `milan1`/`milan2`; `xeonmax` | `znver3`; `sapphirerapids` | 2.34 | GCC 13.2 by module | Slurm 21.08, `seawulf3` |
| `gibbs` | `gibbs` | `znver4`, AVX-512 | 2.39 | GCC 13.3, `c++23` | workstation Slurm 23.11 |
| `leibniz` | `leibniz` | `cortex-a76+crc+crypto`, arm64 | 2.41 | GCC 14.2, `c++26` | workstation Slurm controller 24.11 |
| `debroglie` | `debroglie` | `alderlake` | 2.39 | GCC 13.3, `c++23` | workstation Slurm 23.11 |
| `landau` (TARGET only) | `landau` | `alderlake` | 2.43 | GCC 15.2, `c++26` | workstation Slurm 24.11 |

The environment catalog lives on the MacBook at `/Users/rf/env`; it is not
installed on any remote target. When HOST is macbook, read the local file
`/Users/rf/env/<TARGET>.md` before connecting over SSH. Never look for
`~/env/<TARGET>.md` inside an SSH command or interpret that `~` as TARGET's
home. If the local file is missing or over 90 days old, say so and check the
facts on TARGET instead.

# Research group workstation
Leibniz, Gibbs, Debroglie, Landau; literal `ClusterName=home`. `ssh leibniz`
reaches the Slurm 24.11 controller as TripleB, home on gibbs's NFS share.
`ssh landau` is the local `landau` account; `ssh leibniz 'srun -p debug -w
landau --time=<limit> ...'` runs as TripleB. Always pass `--time`, since
`debug` defaults to infinite. Slurmd: Gibbs/Debroglie 23.11, Landau 24.11.
Debroglie (i9-14900K, 126 GB) and Landau (i9-13900K, 31 GB) expose 24 physical
cores / 32 Linux CPUs, but `config_overrides` advertises 16 cores x 2 threads
while `slurmd -C` detects 8. For hybrid-core benchmarks, record CPU affinity 
and core type. Landau's login shell prepends `/opt/anaconda3` (MKL numpy); use 
`bash -lc` when that environment is intended.

## Gibbs
`ssh gibbs '<cmd>'`. Research dir `/home/gibbs/Desktop/saajid`. Run Python
directly on gibbs, not through Slurm or debroglie, unless asked. Under two
minutes: foreground. Over: `nohup`, stdout and stderr to `out.txt`, PID to
`p.pid`. Any number of cores may be used, but set `-j`, `OMP_NUM_THREADS`,
`MKL_NUM_THREADS`, `OPENBLAS_NUM_THREADS`, and pool sizes explicitly, and state
the number: defaults take all 64 logical CPUs and oversubscribe when nested.

# SeaWulf cluster
Job name is exactly the basename of the directory holding the submit script,
run script, and outputs. Put all Slurm submission options in `#SBATCH`
directives in the submitted script, including job name, partition, time,
resources, output/error paths, and mail settings when used. Invoke it with plain
`sbatch <script>`; do not move those options to `sbatch` command-line flags.
`#SBATCH` directives are not comments; exclude them from comment counts. Never
run compute on a front-end, except <= 5 cores for <= 2 min (hard `timeout 120`).
On GPU partitions, request and use the node's CPU cores. A CPU-only job may
take an idle GPU node when no CPU node is idle: milan `a100*` (64 cores); login
`gpu*`, `v100` (28), `p100` (12). `--mem` is enforced by cgroup on `seawulf3`
(milan) and not on `slurm_cluster` (login): overrunning it is
SIGKILL there and not here. The two clusters have separate queues, job IDs, and
`sacct`; they share only `/gpfs`. Job arrays cap at index 1000. On login, six
`*-28core` partitions share one 156-node pool; pick the shortest that fits both
your walltime and your node count. Non-MPI jobs use `srun --mpi=none`; test MPI
launchers in an allocation on the target node family. Numba: `cache=True`
with `NUMBA_CACHE_DIR` on
node-local `/local` or `/scratch`, never `/gpfs`. Builds, environments, and
outputs go on the home directory `/gpfs/home/saachowdhury` (20 GB / 200k
inodes) by default. Before a run, check the free space with the `q` alias and
estimate what the run will write; only when the estimate exceeds what is left
does that one run go to `/gpfs/scratch/saachowdhury`, which is unbacked and
purged at 45 days. State the estimate and the free figure when you make that
call.

Partition families identify the SeaWulf scheduler. `login` / `slurm_cluster`
has the `*-28core` CPU partitions; `milan` / `seawulf3` has the `*-40core`,
`*-40core-shared`, `*-96core`, HBM, and A100 partitions. Because `/gpfs` is
shared, a job directory or submit script found through either front-end may
belong to the other scheduler. Never infer TARGET from the `/gpfs` path or from
the front-end used to inspect it. When reproducing a job, use its partition
family to select `login` or `milan`, then verify both `ClusterName` and that the
candidate partition exists before editing or submitting. Do not translate a
40/96-core reference job to a 28-core partition merely because it was inspected
through `login`.

The CPU partition wall-time ladder is `debug` = 1 hour, `short` = 4, `large` =
8, `medium` = 12, `long` = 48, and `extended` = 168 hours. Before submission,
verify current limits and idle nodes (e.g. `sinfo | grep idle`). A minor variant
may change partition but must match or exceed the original job's core count and
time limit. Prefer a qualifying idle node; else one idle on the other SeaWulf
cluster or a free, usable gibbs (core match waived); else on milan prefer hbm
over its non-hbm twin (starts fast) unless MaxJobsPerUser binds; choose the
shortest fitting tier. Node floors: `large-*` needs 24 nodes (16 on milan),
`medium-*` 8 (6 on milan); a one-node job has only
`debug`/`short`/`long`/`extended` -- 8 h is `long-*`, not `large-*`.

# Traps
- `ssh host 'cmd'` is a non-login shell and skips `~/.bash_profile`. On login
  that means GCC 4.8.5 and no Slurm. Use `ssh login 'bash -lc "cmd"'`.
- glibc is the portability wall, not `-march`. Build on the oldest
  same-architecture target you must run on. Nothing built on lenovo, landau,
  gibbs, debroglie, or milan will start on login; leibniz is arm64/Linux.
- Front-ends are not their compute nodes. seawulf3 spans 40-core, 96-core, HBM
  96-core and A100 families, so `-march=native` on `milan[12]` is a mistuned
  Zen 3 binary, maybe not executable on the HBM nodes. Build inside a job on
  the target partition, or `-march=x86-64-v3` for anything that must move.
- `sbatch` exports the submitter's modules, and a front-end modulefile need not
  resolve on the node: `swap`/`unload` fail, `set -e` exits silently. Just load.
- AVX-512 exists on gibbs and the seawulf3 HBM nodes (Xeon CPU Max 9468);
  nowhere else. Guard or runtime-dispatch it.
- numpy is netlib BLAS on lenovo, debroglie, leibniz, and gibbs outside
  `bash -lc` (MKL there). Never report a numpy/GEMM timing from them unlabeled.
- Benchmark claims need machine alias, compiler and exact flags, sample size,
  run-to-run variance, and a baseline.

# Confirm before acting
Auto-approval is on; these are the exceptions, since backups do not cover them:
any `rm -rf`, and any `scp` or `rsync` overwriting an existing remote path. The
one standing carve-out: `/morning` may overwrite, unasked, the exact remote
paths in a project's `.morning.toml` `[reduce].overwrite_ok`, and nothing else.

# Coding style
These are preferences agents may not follow by default. Use them unless I ask
for raw scratch style or the task is a contest problem.

## Overengineering — hard limits on every file you produce
- At most 10% of physical lines may contain actual comments, including inline
  comments. Exclude shebangs, preprocessor directives, `#SBATCH`, and markers in
  strings or URLs. Use language-aware tooling when available; otherwise classify
  manually. Report the ratio, prune to fit, and never pad. If unit comments make
  the ceiling binding, keep them, cut other comments, and say so.
- Spend comments on why: invariants, layouts, indices, units, complexity,
  stability assumptions, and departures from canonical methods. Never restate a
  signature or the next line. No section dividers.
- No commented-out dead code. Only `plt.show()` and the contest carve-out are
  excepted; both count against the 10%.
- Keep the numerical or algorithmic core visible. Interface, wrapper,
  factory, and registration lines must never outnumber computing lines.
- No abstraction without two concrete uses today: no single-use virtual base or
  template, and no `std::function` when call and callback are fixed and local.
- One precondition, one check, not `assert` plus guard plus throw plus sentinel.
  `std::optional` is for genuine absence, never uncertainty.
- `shared_ptr` only for genuinely shared dynamic lifetime; default to a value,
  `unique_ptr`, `const&`, or `std::span`. Error-type granularity matches what
  callers actually branch on. No `Manager`/`Helper`/`Wrapper` naming a verb as a
  noun. No mutex or `std::atomic` without a stated concurrent access pattern.

## Formatting — do not silently normalize
- `and` / `or` / `not` in C++, not `&&` / `||` / `!`.
- 4 spaces, K&R braces, always braces. No blank line after an opening `{`.
- Keep small subexpressions tight; separate larger additive terms with spaces:
  `-0.5*a*b + 4*x*y*z - x/(y*exp(3))`.
- Wrapped expressions align under the first operand, operator leading the line.

## Naming and comments
Use terse symbols mirroring equations, with units in a declaration comment:
`Eh = 27.211386245981   # Hartree energy in eV`. Parameter fields and logged
values carry units in their names (`box_width_au`, `temperature_ion_kelvin`).
Declare the file's unit system once at the top.
Comments state a spec before nontrivial state, they don't narrate the code:
`// dp[i] := max score using 0...i excluding i`. Same for array layouts, index
conventions, and unit systems.

## Plotting — emit this scaffolding, not inline styling kwargs
```python
plt.rcParams.update({
    "text.usetex": True, "font.family": ["Computer Modern Roman"],
    "savefig.dpi": 500, "savefig.bbox": "tight",
    "font.size": 20, "lines.markersize": 10,
})
fig, ax = plt.subplots(figsize=(8,8))
ax.plot(x, y, '.')
ax.set_xlabel(r"Time, $t$ (s)")
ax.set_ylabel(r"Final velocity, $v_f$ (m/s)")
fig.savefig("plot.png")
# plt.show()
```
- Axis labels are LaTeX, always `r"Quantity, $symbol$ (units)"`. Units always.
- `plt.show()` stays commented out unless I ask for an interactive plot.
- Comment out `text.usetex` / `font.family` if the figure is headed for a GitHub
  repo — most people have no TeX fonts installed.

## Python
- Short scripts are plain top-level code. No `main()`, no `sys.exit(main())`, no
  profile shim unless I explicitly use line_profiler.
- Leave existing `.format()` alone, including width specs (`"{0: <20}"`).
- Use a frozen dataclass for nontrivial immutable parameter blocks, validated in
  `__post_init__`; a simple script may use one top-level configuration block.
- `rng = np.random.default_rng(seed)`. Never global `np.random` / `random`.

## C++ (C++20/23)
- Choose struct-of-vectors for bulk field access and vector-of-structs for
  record-wise access. Explain performance-sensitive layouts in a comment.
- Validate parameters up front, including *derived-quantity consistency* (`dt`
  against `t_final`/`num_steps`), with a relative tolerance. Error strings start
  `"Error: "`, name the parameter, and give the expected value.
- Round-trip output: `setprecision(17)` or `%.20e`; add CSV headers.
- Use Neumaier accumulation for long sums and `std::hypot` / `expm1` / `log1p`.
  Prefer symplectic methods for long conservative Hamiltonian trajectories; use
  methods consistent with the equations for dissipative or stochastic systems.
- Give me the build line with any timing, including `-O2 -Wall -Wextra -Wshadow
  -Wconversion` and any sanitizers used.
- Contest carve-out (`cp/`, `euler/`, `leetcode/`): `bits/stdc++.h`, `using
  namespace std;`, `#define endl "\n"`, `sync_with_stdio(false)`, and
  single-letter names; `int t; cin >> t;` may share one line.

## Run discipline
- Name job directories for what they run, without timestamps. Output directories
  created by a run use `%Y-%m-%d@%H.%M.%S`.
- Alongside the data write seed, every parameter, git hash, hostname, wall time.
  A result without these is not reproducible.
- Before a long job, print predicted runtime and per-worker assignment, behind a
  `timeonly` dry-run switch. Progress output is quantitative and carries units.
- Keep config in one top-level block or struct, never scattered.

## Tests
Give nontrivial reusable components focused tests; tiny helpers
may be covered through their caller. For numerics, where applicable:
1. analytic limit — harmonic, two-body, non-interacting, `n=1`
2. conservation — energy drift bound, normalization, time-reversal symmetry
3. convergence order — halve `dt`, assert error falls by the expected power
4. determinism — same seed, bitwise-identical output
5. bad parameters raise

## Habits I'm building — flag, don't silently fix
- Source belongs in git. Dated directories are for outputs, not versions
  (`pa.cpp` → `pa1.cpp` → `pa2.cpp` is a hand-rolled git).
- Benchmarks record machine, compiler, flags, n, variance, and a baseline.
- Backtests need point-in-time data, no lookahead, costs, out-of-sample split.
