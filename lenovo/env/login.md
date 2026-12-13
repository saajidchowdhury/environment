### login2


IDENTITY
- hostname -s: login2
- hostname -f: login2.cm.cluster
- uname: Linux 3.10.0-1160.119.1.el7.x86_64 x86_64
- probe-verified: 2026-10-28

HARDWARE
- CPU: Intel(R) Xeon(R) CPU E5-2690 v3 @ 2.60GHz
- vendor: GenuineIntel
- topology: 48 logical, 24 physical cores (12/socket x 2 sockets), 2 threads/core
- NUMA nodes: 2
- cache: L1d cache=32K L1i cache=32K L2 cache=256K L3 cache=30720K 
- SIMD: avx avx2 fma sse4_2 
- gcc -march=native resolves to: haswell
- RAM: 252 GB
- GPU: none detected
- storage: 20G total, 1.4G free, mounted /gpfs
- interconnect: mlx4_0,mlx5_0,mlx5_1

OS AND SHELL
- OS: CentOS Linux 7 (Core)
- kernel: 3.10.0-1160.119.1.el7.x86_64
- libc: ldd (GNU libc) 2.17
- session: <none>
- shell: /bin/bash
- sudo: no or password-required

TOOLCHAIN
- gcc: gcc (GCC) 13.2.0
- g++: g++ (GCC) 13.2.0
- highest -std accepted by g++: c++23
- make: GNU Make 3.82
- python3: Python 3.6.8
- srun: slurm 17.11.12
- python3 packages: <unavailable>
- python3 interpreters on PATH: python3.6 python3.6m 
- numpy BLAS: <unavailable>
- profilers/debuggers:  gdb nsys
- loaded modules: Currently Loaded Modulefiles:  1) slurm/17.11.12   2) gcc/13.2.0   

SCHEDULER
- slurm: slurm 17.11.12
- cluster: slurm_cluster
- accounts: pn_jepe052622s||normal;pn_bele072020s||normal default||normal

Partitions:

```
PARTITION            NODES CPUS       MEMORY       GRES                 TIMELIMIT    AVAIL     
gpu                  6     28         128836+      gpu:4                8:00:00      up        
p100                 1     12         64335        gpu:2                1-00:00:00   up        
gpu-long             6     28         128836+      gpu:4                2-00:00:00   up        
gpu-large            6     28         128836+      gpu:4                8:00:00      up        
debug-28core         156   28         128843+      (null)               1:00:00      up        
extended-28core      156   28         128843+      (null)               7-00:00:00   up        
large-28core         156   28         128843+      (null)               8:00:00      up        
long-28core          156   28         128843+      (null)               2-00:00:00   up        
medium-28core        156   28         128843+      (null)               12:00:00     up        
short-28core         156   28         128843+      (null)               4:00:00      up        
v100                 2     28         128844       gpu:2                1-00:00:00   up        
```

Idle nodes now:

```
PARTITION            NODES  NODELIST
gpu                  5      sn-nvda[3,5-8]
p100                 1      cn-nvidia
gpu-long             5      sn-nvda[3,5-8]
gpu-large            5      sn-nvda[3,5-8]
debug-28core         89     sn[001-004,006,023-036,040,047-098,106,116,128-131,134,140,145,147-151,154-156]
extended-28core      89     sn[001-004,006,023-036,040,047-098,106,116,128-131,134,140,145,147-151,154-156]
large-28core         89     sn[001-004,006,023-036,040,047-098,106,116,128-131,134,140,145,147-151,154-156]
long-28core          89     sn[001-004,006,023-036,040,047-098,106,116,128-131,134,140,145,147-151,154-156]
medium-28core        89     sn[001-004,006,023-036,040,047-098,106,116,128-131,134,140,145,147-151,154-156]
short-28core         89     sn[001-004,006,023-036,040,047-098,106,116,128-131,134,140,145,147-151,154-156]
v100                 1      sn-nvda2
```

FILESYSTEM
- HOME: /gpfs/home/saachowdhury
- cwd filesystem: gpfs on /gpfs
- path /gpfs/home/saachowdhury: exists, 1.4G free
- path /gpfs/scratch/saachowdhury: exists, 20T free
- path /scratch: exists, 202G free
- path /tmp: exists, 202G free
- path /local: exists, 202G free

POLICY AND GUARDRAILS
- <hand-written: resource cap, forbidden actions, confirm-before>

QUIRKS
- `login.seawulf.stonybrook.edu` round-robins between login1 (Xeon E5-2650 v3,
  2 x 10 cores, 40 threads, 25 MB L3 per socket, IB `mlx4_0` only) and login2
  (this probe). Same OS, glibc 2.17, modules, and `-march=native` = `haswell`.
  Verified 2026-10-28.
- 28-core compute node `sn006` (`srun lscpu`, 2026-10-28): Xeon E5-2683 v3,
  2 x 14 cores, 1 thread/core (SMT off), 2 NUMA nodes, `haswell`, glibc 2.17, no
  AVX-512. Other `sn` nodes not checked.
- Python with numpy needs `module load anaconda/3`: Python 3.11.15, numpy 2.2.6
  (job 104627, 2026-10-28). `python/3.14.6`, `python/3.9.7` and the system 3.6.8
  have no numpy.

OPEN / UNVERIFIED
- <anything above that printed <unavailable>>
