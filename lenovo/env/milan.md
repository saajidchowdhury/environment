### milan1


IDENTITY
- hostname -s: milan1
- hostname -f: milan1.cm.cluster
- uname: Linux 5.14.0-687.46.1.el9_8.x86_64 x86_64
- probe-verified: 2026-10-28

HARDWARE
- CPU: AMD EPYC 7513 32-Core Processor
- vendor: AuthenticAMD
- topology: 128 logical, 64 physical cores (32/socket x 2 sockets), 2 threads/core
- NUMA nodes: 2
- cache: L1d cache=2 MiB (64 instances) L1i cache=2 MiB (64 instances) L2 cache=32 MiB (64 instances) L3 cache=256 MiB (8 instances) 
- SIMD: avx avx2 fma sse4_2 
- gcc -march=native resolves to: znver3
- RAM: 503 GB
- GPU: none detected
- storage: 20G total, 1.4G free, mounted /gpfs
- interconnect: mlx5_0,mlx5_1,mlx5_2

OS AND SHELL
- OS: Rocky Linux 9.8 (Blue Onyx)
- kernel: 5.14.0-687.46.1.el9_8.x86_64
- libc: ldd (GNU libc) 2.34
- session: tty
- shell: /bin/bash
- sudo: no or password-required

TOOLCHAIN
- gcc: gcc (GCC) 13.2.0
- g++: g++ (GCC) 13.2.0
- highest -std accepted by g++: c++23
- cmake: cmake version 3.31.8
- ninja: 1.10.2
- make: GNU Make 4.3
- python3: Python 3.9.25
- mpirun: <unavailable>
- srun: slurm 21.08.8-2
- mpicxx wraps: <unavailable>
- python3 packages: numpy 1.23.5
- python3 interpreters on PATH: python3.9 python3.9-config python3.9-x86_64-config python3.12 
- numpy BLAS: <unavailable>
- profilers/debuggers:  gdb valgrind
- loaded modules: Currently Loaded Modulefiles:  1) slurm/seawulf3/21.08.8   2) gcc/13.2.0   

SCHEDULER
- slurm: slurm 21.08.8-2
- cluster: seawulf3
- accounts: default||normal;pn_jepe052622s||normal pn_bele072020s||normal

Partitions:

```
PARTITION            NODES CPUS       MEMORY       GRES                 TIMELIMIT    AVAIL     
a100                 11    64         257373       gpu:a100:4(S:0-1)    8:00:00      up        
a100-large           11    64         257373       gpu:a100:4(S:0-1)    8:00:00      up        
a100-long            11    64         257373       gpu:a100:4(S:0-1)    2-00:00:00   up        
debug-40core         69    40+        191857+      (null)               1:00:00      up        
extended-40core      69    40+        191857+      (null)               7-00:00:00   up        
extended-40core-shar 69    40+        191857+      (null)               7-00:00:00   up        
extended-96core      48    96+        257608+      (null)               7-00:00:00   up        
extended-96core-shar 48    96+        257608+      (null)               7-00:00:00   up        
hbm-1tb-long-96core  4     96         1031807      (null)               2-00:00:00   up        
hbm-extended-96core  90    96         388734       (null)               7-00:00:00   up        
hbm-large-96core     90    96         388734       (null)               8:00:00      up        
hbm-long-96core      90    96         388734       (null)               2-00:00:00   up        
hbm-medium-96core    90    96         388734       (null)               12:00:00     up        
hbm-short-96core     90    96         388734       (null)               4:00:00      up        
large-40core         69    40+        191857+      (null)               8:00:00      up        
large-96core         48    96+        257608+      (null)               8:00:00      up        
long-40core          69    40+        191857+      (null)               2-00:00:00   up        
long-40core-shared   69    40+        191857+      (null)               2-00:00:00   up        
long-96core          48    96+        257608+      (null)               2-00:00:00   up        
long-96core-shared   48    96+        257608+      (null)               2-00:00:00   up        
medium-40core        69    40+        191857+      (null)               12:00:00     up        
medium-96core        48    96+        257608+      (null)               12:00:00     up        
short-40core         69    40+        191857+      (null)               4:00:00      up        
short-40core-shared  69    40+        191857+      (null)               4:00:00      up        
short-96core         48    96+        257608+      (null)               4:00:00      up        
short-96core-shared  48    96+        257608+      (null)               4:00:00      up        
```

Idle nodes now:

```
PARTITION            NODES  NODELIST
a100                 0      
a100-large           0      
a100-long            0      
debug-40core         0      
extended-40core      0      
extended-40core-shar 0      
extended-96core      5      dg[008,032,034,036,041]
extended-96core-shar 5      dg[008,032,034,036,041]
hbm-1tb-long-96core  0      
hbm-extended-96core  0      
hbm-large-96core     0      
hbm-long-96core      0      
hbm-medium-96core    0      
hbm-short-96core     0      
large-40core         0      
large-96core         5      dg[008,032,034,036,041]
long-40core          0      
long-40core-shared   0      
long-96core          5      dg[008,032,034,036,041]
```

FILESYSTEM
- HOME: /gpfs/home/saachowdhury
- cwd filesystem: gpfs on /gpfs
- path /gpfs/home/saachowdhury: exists, 1.4G free
- path /gpfs/scratch/saachowdhury: exists, 20T free
- path /tmp: exists, 1.4T free
- path /local: exists, 1.4T free

POLICY AND GUARDRAILS
- <hand-written: resource cap, forbidden actions, confirm-before>

QUIRKS
- `milan.seawulf.stonybrook.edu` round-robins between milan1 and milan2.
  Probes of both on 2026-10-28 were identical apart from the hostname.
- Front-ends moved from Rocky 9.6 to 9.8 between 2026-09-17 and 2026-10-28:
  CMake 3.26.5 to 3.31.8, Ninja 1.10.2 added, `lldb` removed,
  `/usr/bin/python3.12` (no numpy) added. glibc is still 2.34.
- `sbatch` exports the submitting shell's environment, modules included. A gcc
  module loaded on the front-end resolves through `/etc/modulefiles/milan`, but
  a compute node resolves per architecture (`/etc/modulefiles/skylake/...`),
  where that file does not exist. Inside a batch job `module swap gcc
  gcc/13.2.0` and `module unload gcc` therefore both return 1, while a plain
  `module load gcc/13.2.0` succeeds. Under `set -e` the failing swap or unload
  kills the job in seconds, and with its stderr sent to /dev/null the log is
  empty, so the only symptom is exit code 1. Load without swapping, then verify
  the compiler (`g++ -dumpversion`). Verified 2026-09-17: jobs 2182522-2182527
  died this way; diagnostic job 2182761 on dg013 isolated it.
- Compute-node toolchain (dg013, 2026-09-17): `/cm/local/modulefiles` carries
  gcc/11.2.0, `/etc/modulefiles/milan` carries gcc/13.2.0 and gcc13-stack;
  gcc/13.2.0 lands at `/gpfs/software/gcc/13.2.0/bin/g++`.
- Node names: `dn###` 40-core, `dg###` 96-core, `xm###` HBM,
  `a100-01`..`a100-11`.
- Two 96-core node families: `dg*` serves long/short/medium/large/extended-96core
  (96 cores, 257 GB) and `xm*` serves the hbm-* partitions (96 cores, 388 GB).
  Both are 2 sockets x 48 cores. There is no debug-96core partition, so the
  shortest 96-core queue is short-96core (4 h) and an 8 h single-node job needs
  long-96core.
- `dg008` (`srun lscpu`, 2026-10-28): AMD EPYC 7643, 2 x 48 cores, 1
  thread/core, 8 NUMA nodes, `znver3`, glibc 2.34, no AVX-512.
- `xm062` (`srun lscpu`, 2026-10-28): Intel Xeon CPU Max 9468, 2 x 48 cores, 1
  thread/core, 16 NUMA nodes, `sapphirerapids`, glibc 2.34, **AVX-512** (13
  `avx512*` flags incl. bf16). A Zen 3 binary from the front-end is mistuned
  here.
- Python with numpy: `python/3.11.2` (numpy 1.24.2; used by job 2353020) or
  `anaconda/3` (Python 3.11.15, numpy 2.2.6). `python/3.14.6` and
  `/usr/bin/python3.12` have no numpy; `python/3.12.0` is unchecked.
- The `q` quota alias exists only in an interactive shell (`bash -ic q`), and
  `mmlsquota` is not on PATH in `bash -lc`. Call
  `/usr/lpp/mmfs/bin/mmlsquota --block-size auto -j saachowdhury-home -v mmfs1`.
- Home quota is 20 GB and 204800 files: 18.62 GB and 112,742 files used on
  2026-10-28 (17.3 GB on 2026-09-17).

OPEN / UNVERIFIED
- <anything above that printed <unavailable>>
