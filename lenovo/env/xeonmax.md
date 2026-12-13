### xeonmax


IDENTITY
- hostname -s: xeonmax
- hostname -f: xeonmax.cm.cluster
- uname: Linux 5.14.0-687.46.1.el9_8.x86_64 x86_64
- probe-verified: 2026-10-28

HARDWARE
- CPU: Intel(R) Xeon(R) Platinum 8468
- vendor: GenuineIntel
- topology: 192 logical, 96 physical cores (48/socket x 2 sockets), 2 threads/core
- NUMA nodes: 2
- cache: L1d cache=4.5 MiB (96 instances) L1i cache=3 MiB (96 instances) L2 cache=192 MiB (96 instances) L3 cache=210 MiB (2 instances) 
- SIMD: avx avx2 avx512_bf avx512_bitalg avx512bw avx512cd avx512dq avx512f avx512_fp avx512ifma avx512_vbmi avx512vbmi avx512vl avx512_vnni avx512_vpopcntdq fma sse4_2 
- gcc -march=native resolves to: sapphirerapids
- RAM: 504 GB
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
debug-40core         1      dn027
extended-40core      1      dn027
extended-40core-shar 1      dn027
extended-96core      4      dg[032,034,036,041]
extended-96core-shar 4      dg[032,034,036,041]
hbm-1tb-long-96core  0      
hbm-extended-96core  0      
hbm-large-96core     0      
hbm-long-96core      0      
hbm-medium-96core    0      
hbm-short-96core     0      
large-40core         1      dn027
large-96core         4      dg[032,034,036,041]
long-40core          1      dn027
long-40core-shared   1      dn027
long-96core          4      dg[032,034,036,041]
```

FILESYSTEM
- HOME: /gpfs/home/saachowdhury
- cwd filesystem: gpfs on /gpfs
- path /gpfs/home/saachowdhury: exists, 1.4G free
- path /gpfs/scratch/saachowdhury: exists, 20T free
- path /tmp: exists, 402G free
- path /local: exists, 402G free

POLICY AND GUARDRAILS
- <hand-written: resource cap, forbidden actions, confirm-before>

QUIRKS
- Third `seawulf3` front-end, made known by an HPC support email. It resolves to
  a single host. Same cluster, Slurm, OS, glibc, modules, `/gpfs`, account and
  SSH host keys as milan1/milan2. The CPU, its `-march=native`, and node-local
  disk differ. Verified 2026-10-28.
- Xeon Platinum 8468 is the Sapphire Rapids core of the `xm` HBM nodes (Xeon CPU
  Max 9468), so `-march=native` here targets the `hbm-*` partitions, which milan1
  and milan2 cannot. Untested: run such a binary on an `xm` node before relying
  on it. The 8468 has no on-package HBM, and SMT is on here (192 threads) but off
  on the `xm` nodes.
- Front-end rule as milan: build here, never compute.
- SSH alias `xeonmax` on lenovo and macbook (added 2026-10-28), using each
  machine's SeaWulf key.

OPEN / UNVERIFIED
- <anything above that printed <unavailable>>
