### landau


IDENTITY
- hostname -s: landau
- hostname -f: landau
- uname: Linux 7.0.0-29-generic x86_64
- probe-verified: 2026-10-28; selected fields rechecked 2026-12-12

HARDWARE
- CPU: 13th Gen Intel(R) Core(TM) i9-13900K
- vendor: GenuineIntel
- topology: 32 logical CPUs, 24 physical cores (8 with two threads, 16 with one thread)
- NUMA nodes: 1
- cache: L1d cache=896 KiB (24 instances) L1i cache=1.3 MiB (24 instances) L2 cache=32 MiB (12 instances) L3 cache=36 MiB (1 instance) 
- SIMD: avx avx2 fma sse4_2 
- gcc -march=native resolves to: alderlake
- RAM: 31 GB
- GPU: Intel Arc A310 (`8086:56a6`), driver `i915`
- storage: 915 GiB root NVMe (ext4); 3.6 TiB Gibbs share at `/mnt/UnifiedStorage` (NFSv4)

OS AND SHELL
- OS: Ubuntu 26.04 LTS
- kernel: 7.0.0-29-generic
- libc: ldd (Ubuntu GLIBC 2.43-2ubuntu2.8) 2.43
- session: tty
- shell: /bin/bash
- sudo: no or password-required

TOOLCHAIN
- gcc: gcc (Ubuntu 15.2.0-16ubuntu1) 15.2.0
- g++: g++ (Ubuntu 15.2.0-16ubuntu1) 15.2.0
- highest -std accepted by g++: c++26
- cmake: cmake version 4.2.3
- make: GNU Make 4.4.1
- python3: Python 3.14.6
- mpirun: HYDRA build details:
- mpicxx wraps: x86_64-conda-linux-gnu-c++ -I/opt/anaconda3/include -I/opt/anaconda3/include -L/opt/anaconda3/lib -Wl,-rpath,/opt/anacon
- python3 packages: numpy 2.4.6, scipy 1.18.0, numba 0.65.1, mpi4py 4.0.3, pandas 3.0.3, matplotlib 3.11.0
- python3 interpreters on PATH: python3.1 python3.14 python3.14-config 
- numpy BLAS: mkl-sdl
- profilers/debuggers:  perf gdb

SCHEDULER
- Slurm node: slurmd 24.11.5; controller Leibniz, `ClusterName=home`
- partition: `debug`, with an unlimited default wall time; always pass `--time`
- configured resources: 16 cores per socket and 32 CPUs

FILESYSTEM
- HOME: /home/landau (ext4, local) via `ssh landau`; TripleB via srun gets
  /mnt/UnifiedStorage/home/TripleB (nfs4 from gibbs:/home/gibbs/Desktop/UnifiedStorage)
- path /tmp: 16 GiB tmpfs

POLICY AND GUARDRAILS
- <hand-written: resource cap, forbidden actions, confirm-before>

QUIRKS
- Probed through `ssh leibniz 'srun -p debug -w landau --time=00:05:00 bash -lc
  "bash -s"'`, so the toolchain lines are the `bash -lc` environment
  (`/opt/anaconda3`, numpy on MKL) and `cwd` is the NFS home. A non-login shell
  gets `/usr/bin/python3` 3.14.4 with none of the scientific packages.
- Query Slurm through Leibniz. `srun` is absent from Landau's direct SSH PATH.
- `ssh landau` (lenovo and macbook `~/.ssh/config`, key `id_ed25519_leibniz`)
  logs into the local `landau` account; its login shell gets `/opt/anaconda3`
  from `/etc/profile.d/anaconda.sh`. Direct SSH from the MacBook was verified
  2026-12-12. Lenovo has the same configured alias.

OPEN / UNVERIFIED
- <anything above that printed <unavailable>>
