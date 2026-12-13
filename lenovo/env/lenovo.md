### lenovo


IDENTITY
- hostname -s: lenovo
- hostname -f: lenovo
- uname: Linux 7.0.0-38-generic x86_64
- probe-verified: 2026-10-28

HARDWARE
- CPU: AMD Ryzen 5 7235HS
- vendor: AuthenticAMD
- topology: 8 logical, 4 physical cores (4/socket x 1 sockets), 2 threads/core
- NUMA nodes: 1
- cache: L1d cache=128 KiB (4 instances) L1i cache=128 KiB (4 instances) L2 cache=2 MiB (4 instances) L3 cache=8 MiB (1 instance) 
- SIMD: avx avx2 fma sse4_2 
- gcc -march=native resolves to: znver3
- RAM: 15 GB
- GPU: NVIDIA GeForce RTX 4050 Laptop GPU, 6141 MiB, 8.9, 595.99.02
- storage: 468G total, 229G free, mounted /

OS AND SHELL
- OS: Ubuntu 26.04 LTS
- kernel: 7.0.0-38-generic
- libc: ldd (Ubuntu GLIBC 2.43-2ubuntu2.4) 2.43
- session: wayland
- shell: /bin/bash
- sudo: no or password-required

TOOLCHAIN
- gcc: gcc (Ubuntu 15.2.0-16ubuntu1) 15.2.0
- g++: g++ (Ubuntu 15.2.0-16ubuntu1) 15.2.0
- highest -std accepted by g++: c++26
- make: GNU Make 4.4.1
- python3: Python 3.14.4
- mpirun: <unavailable>
- mpicxx wraps: g++ -I/usr/lib/x86_64-linux-gnu/openmpi/include -I/usr/lib/x86_64-linux-gnu/openmpi/include/openmpi -L/usr/lib/x86_64-li
- python3 packages: numpy 2.3.5, scipy 1.16.3, numba 0.64.0, mpi4py 4.1.1, pandas 2.3.3, matplotlib 3.10.7+dfsg1
- python3 interpreters on PATH: python3.14 python3.14-config 
- numpy BLAS: blas
- profilers/debuggers:  perf gdb

SCHEDULER
- scheduler: none detected (bare machine)

FILESYSTEM
- HOME: /home/saajidchowdhury
- cwd filesystem: ext4 on /
- path /tmp: exists, 7.4G free

POLICY AND GUARDRAILS
- <hand-written: resource cap, forbidden actions, confirm-before>

QUIRKS
- SSH aliases (2026-10-28): `login`, `milan`, `gibbs`, `macbook`, `leibniz`,
  `debroglie`, each with its own key `~/.ssh/id_ed25519_<host>`. The `leibniz`
  and `debroglie` entries were added 2026-10-28; before that they were reachable
  only by hopping through macbook. Landau: `ssh leibniz 'srun -p debug -w landau
  --time=<limit> ...'`.
- `numpy BLAS` reports `blas`: reference netlib, not OpenBLAS.
- `mpicxx` exists but `mpirun` does not: a partial OpenMPI install.

OPEN / UNVERIFIED
- <anything above that printed <unavailable>>
