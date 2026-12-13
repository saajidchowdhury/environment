### debroglie


IDENTITY
- hostname -s: debroglie
- hostname -f: debroglie
- uname: Linux 7.0.0-28-generic x86_64
- probe-verified: 2026-10-28

HARDWARE
- CPU: Intel(R) Core(TM) i9-14900K
- vendor: GenuineIntel
- topology: 32 logical, 24 physical cores (24/socket x 1 sockets), 2 threads/core
- NUMA nodes: 1
- cache: L1d cache=896 KiB (24 instances) L1i cache=1.3 MiB (24 instances) L2 cache=32 MiB (12 instances) L3 cache=36 MiB (1 instance) 
- SIMD: avx avx2 fma sse4_2 
- gcc -march=native resolves to: alderlake
- RAM: 126 GB
- GPU: none detected
- storage: 1.8T total, 1.7T free, mounted /

OS AND SHELL
- OS: Ubuntu 24.04.1 LTS
- kernel: 7.0.0-28-generic
- libc: ldd (Ubuntu GLIBC 2.39-0ubuntu8.9) 2.39
- session: tty
- shell: /bin/bash
- sudo: no or password-required

TOOLCHAIN
- gcc: gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0
- g++: g++ (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0
- highest -std accepted by g++: c++23
- cmake: cmake version 3.28.3
- make: GNU Make 4.3
- python3: Python 3.12.3
- mpirun: mpirun (Open MPI) 4.1.6
- srun: slurm-wlm 23.11.4
- mpicxx wraps: g++ -I/usr/lib/x86_64-linux-gnu/openmpi/include -I/usr/lib/x86_64-linux-gnu/openmpi/include/openmpi -L/usr/lib/x86_64-li
- python3 packages: numpy 1.26.4, scipy 1.11.4, numba 0.65.1, pandas 2.1.4+dfsg, matplotlib 3.6.3
- python3 interpreters on PATH: python3.12 python3.12-config 
- numpy BLAS: blas
- profilers/debuggers:  perf gdb

SCHEDULER
- slurm: slurm-wlm 23.11.4
- cluster: home
- accounts: <unavailable>

Partitions:

```
PARTITION            NODES CPUS       MEMORY       GRES                 TIMELIMIT    AVAIL     
debug*               3     32+        30000+       (null)               infinite     up        
```

Idle nodes now:

```
PARTITION            NODES  NODELIST
debug*               3      debroglie,gibbs,landau
```

FILESYSTEM
- HOME: /home/debroglie
- cwd filesystem: ext4 on /
- path /tmp: exists, 1.7T free

POLICY AND GUARDRAILS
- <hand-written: resource cap, forbidden actions, confirm-before>

QUIRKS
- <hand-written>

OPEN / UNVERIFIED
- <anything above that printed <unavailable>>
