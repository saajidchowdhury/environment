### leibniz


IDENTITY
- hostname -s: leibniz
- hostname -f: leibniz
- uname: Linux 6.12.75+rpt-rpi-2712 aarch64
- probe-verified: 2026-10-28

HARDWARE
- CPU: Cortex-A76
- vendor: ARM
- topology: 4 logical, 0 physical cores (/socket x - sockets), 1 threads/core
- NUMA nodes: 4
- cache: L1d cache=256 KiB (4 instances) L1i cache=256 KiB (4 instances) L2 cache=2 MiB (4 instances) L3 cache=2 MiB (1 instance) 
- SIMD: <unavailable>
- gcc -march=native resolves to: <unavailable>
- RAM: 2 GB
- GPU: none detected
- storage: 3.6T total, 3.2T free, mounted /mnt/UnifiedStorage

OS AND SHELL
- OS: Debian GNU/Linux 13 (trixie)
- kernel: 6.12.75+rpt-rpi-2712
- libc: ldd (Debian GLIBC 2.41-12+rpt1+deb13u2) 2.41
- session: tty
- shell: /bin/bash
- sudo: no or password-required

TOOLCHAIN
- gcc: gcc (Debian 14.2.0-19) 14.2.0
- g++: g++ (Debian 14.2.0-19) 14.2.0
- highest -std accepted by g++: c++26
- ninja: 1.12.1
- make: GNU Make 4.4.1
- python3: Python 3.13.5
- srun: slurm-wlm 24.11.5
- python3 packages: numpy 2.2.4
- python3 interpreters on PATH: python3.13 python3.13-config 
- numpy BLAS: blas
- profilers/debuggers:  gdb

SCHEDULER
- slurm: slurm-wlm 24.11.5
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
- HOME: /mnt/UnifiedStorage/home/TripleB
- cwd filesystem: nfs4 on /mnt/UnifiedStorage
- path /tmp: exists, 1004M free

POLICY AND GUARDRAILS
- <hand-written: resource cap, forbidden actions, confirm-before>

QUIRKS
- <hand-written>

OPEN / UNVERIFIED
- <anything above that printed <unavailable>>
