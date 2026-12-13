### gibbs


IDENTITY
- hostname -s: gibbs
- hostname -f: gibbs
- uname: Linux 7.0.0-30-generic x86_64
- probe-verified: 2026-10-28

HARDWARE
- CPU: AMD Ryzen Threadripper 7970X 32-Cores
- vendor: AuthenticAMD
- topology: 64 logical, 32 physical cores (32/socket x 1 sockets), 2 threads/core
- NUMA nodes: 1
- cache: L1d cache=1 MiB (32 instances) L1i cache=1 MiB (32 instances) L2 cache=32 MiB (32 instances) L3 cache=128 MiB (4 instances) 
- SIMD: avx avx2 avx512_bf avx512_bitalg avx512bw avx512cd avx512dq avx512f avx512ifma avx512_vbmi avx512vbmi avx512vl avx512_vnni avx512_vpopcntdq fma sse4_2 
- gcc -march=native resolves to: znver4
- RAM: 125 GB
- GPU: none detected
- storage: 1.8T total, 1.7T free, mounted /

OS AND SHELL
- OS: Ubuntu 24.04.4 LTS
- kernel: 7.0.0-30-generic
- libc: ldd (Ubuntu GLIBC 2.39-0ubuntu8.9) 2.39
- session: tty
- shell: /bin/bash
- sudo: no or password-required

TOOLCHAIN
- gcc: gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0
- g++: g++ (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0
- highest -std accepted by g++: c++23
- make: GNU Make 4.3
- python3: Python 3.13.5
- mpirun: HYDRA build details:
- srun: slurm-wlm 23.11.4
- mpicxx wraps: c++ -I/home/gibbs/anaconda3/include -L/home/gibbs/anaconda3/lib -Wl,-rpath -Wl,/home/gibbs/anaconda3/lib -Wl,--enable-ne
- python3 packages: numpy 2.1.3, scipy 1.15.3, numba 0.61.0, mpi4py 4.1.1, pandas 2.2.3, matplotlib 3.10.0, torch 2.13.0+cpu
- python3 interpreters on PATH: python3.1 python3.12 python3.12-config python3.12-coverage python3.13 python3.13-config 
- numpy BLAS: mkl-sdl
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
- HOME: /home/gibbs
- cwd filesystem: ext4 on /
- path /tmp: exists, 1.7T free

POLICY AND GUARDRAILS
- <hand-written: resource cap, forbidden actions, confirm-before>

QUIRKS
- This probe ran under `bash -lc`. `~/.bash_profile` prepends MATLAB R2024b and
  `~/anaconda3/bin`, so a login shell gets Python 3.13.5, numpy 2.1.3 on MKL and
  MPICH Hydra `mpirun`. A plain `ssh gibbs 'cmd'` is non-login and gets the apt
  stack instead: `/usr/bin/python3` 3.12.3, numpy 1.26.4 on reference netlib
  `blas`, scipy 1.11.4, Open MPI 4.1.6. State which shell produced any timing.
  Verified 2026-10-28.
- `/home/gibbs` is a shared account; other files there are someone else's.

OPEN / UNVERIFIED
- <anything above that printed <unavailable>>
