#!/usr/bin/env bash
# Emit a machine dossier in env.md schema order. Read-only; installs nothing.
# Usage:  bash probe.sh > ~/env/<alias>.md
#         ssh gibbs 'bash -s' < probe.sh > ~/env/gibbs.md
set -uo pipefail

have() { command -v "$1" >/dev/null 2>&1; }
kv()   { printf -- '- %s: %s\n' "$1" "${2:-<unavailable>}"; }
try()  { "$@" 2>/dev/null | head -n "${LIM:-1}"; }
sec()  { printf '\n%s\n' "$1"; }

OS="$(uname -s)"
USER="${USER:-$(id -un)}"

printf '### %s\n\n' "$(hostname -s 2>/dev/null || hostname)"
sec "IDENTITY"
kv "hostname -s" "$(hostname -s 2>/dev/null || hostname)"
kv "hostname -f" "$(hostname -f 2>/dev/null)"
kv "uname" "$(uname -srm)"
kv "probe-verified" "$(date +%F)"

sec "HARDWARE"
if [ "$OS" = Darwin ]; then
  kv "model"  "$(sysctl -n hw.model)"
  kv "CPU"    "$(sysctl -n machdep.cpu.brand_string)"
  kv "cores"  "perf=$(sysctl -n hw.perflevel0.physicalcpu 2>/dev/null) eff=$(sysctl -n hw.perflevel1.physicalcpu 2>/dev/null) logical=$(sysctl -n hw.logicalcpu)"
  kv "cache"  "L1d=$(sysctl -n hw.perflevel0.l1dcachesize 2>/dev/null) L2=$(sysctl -n hw.perflevel0.l2cachesize 2>/dev/null)"
  kv "RAM"    "$(( $(sysctl -n hw.memsize) / 1024 / 1024 / 1024 )) GB"
  kv "SIMD"   "NEON (arm64); no AVX"
  kv "GPU"    "integrated Apple GPU, unified memory; Metal only"
  kv "storage" "$(df -h / | awk 'NR==2{print $2" total, "$4" free"}')"
else
  if have lscpu; then
    kv "CPU"    "$(lscpu | awk -F: '/Model name/{gsub(/^ +/,"",$2); print $2; exit}')"
    kv "vendor" "$(lscpu | awk -F: '/Vendor ID/{gsub(/^ +/,"",$2); print $2; exit}')"
    kv "topology" "$(lscpu | awk -F: '/^CPU\(s\):/{gsub(/^ +/,"",$2); c=$2} /^Core\(s\) per socket:/{gsub(/^ +/,"",$2); pc=$2} /Thread\(s\) per core/{gsub(/^ +/,"",$2); t=$2} /Socket\(s\)/{gsub(/^ +/,"",$2); s=$2} END{printf "%s logical, %s physical cores (%s/socket x %s sockets), %s threads/core", c, pc*s, pc, s, t}')"
    kv "NUMA nodes" "$(lscpu | awk -F: '/NUMA node\(s\)/{gsub(/^ +/,"",$2); print $2; exit}')"
    kv "cache" "$(lscpu | awk -F: '/^L[123]/{gsub(/^ +/,"",$2); printf "%s=%s ", $1, $2} END{print ""}')"
    kv "SIMD" "$(lscpu | tr ' ' '\n' | grep -oE 'avx512[a-z_]*|avx2|avx|sse4_2|fma' | sort -u | tr '\n' ' ')"
  fi
  # Correct -march for this CPU, straight from the compiler.
  if have gcc; then
    kv "gcc -march=native resolves to" "$(gcc -Q --help=target -march=native 2>/dev/null | awk '/^  -march=/{print $2; exit}')"
  fi
  kv "RAM" "$(awk '/MemTotal/{printf "%.0f GB", $2/1024/1024}' /proc/meminfo 2>/dev/null)"
  if have nvidia-smi; then
    LIM=4 kv "GPU" "$(nvidia-smi --query-gpu=name,memory.total,compute_cap,driver_version --format=csv,noheader 2>/dev/null | paste -sd'; ' -)"
  elif have rocminfo; then
    kv "GPU" "$(rocminfo 2>/dev/null | awk -F: '/gfx/{print $2; exit}')"
  else
    kv "GPU" "none detected"
  fi
  kv "storage" "$(df -h . | awk 'NR==2{print $2" total, "$4" free, mounted "$6}')"
  have ibstat && kv "interconnect" "$(ibstat -l 2>/dev/null | paste -sd, -)"
fi

sec "OS AND SHELL"
if [ "$OS" = Darwin ]; then
  kv "OS" "macOS $(sw_vers -productVersion) build $(sw_vers -buildVersion)"
  kv "SDK" "$(xcrun --show-sdk-version 2>/dev/null)"
  kv "package manager" "$(have brew && brew --version | head -1 || echo none)"
else
  kv "OS" "$( [ -r /etc/os-release ] && . /etc/os-release && echo "$PRETTY_NAME" )"
  kv "kernel" "$(uname -r)"
  kv "libc" "$(ldd --version 2>/dev/null | head -1)"
  kv "session" "${XDG_SESSION_TYPE:-<none>}"
fi
kv "shell" "$SHELL"
kv "sudo" "$(sudo -n true 2>/dev/null && echo 'passwordless' || echo 'no or password-required')"

sec "TOOLCHAIN"
for c in gcc g++ clang clang++ icpx nvcc; do
  have "$c" && kv "$c" "$("$c" --version 2>/dev/null | head -1)"
done
if have g++; then
  for std in 26 23 20; do
    if echo 'int main(){}' | g++ -std=c++$std -x c++ - -o /dev/null 2>/dev/null; then
      kv "highest -std accepted by g++" "c++$std"; break
    fi
  done
fi
for t in cmake ninja make python3 mpirun srun; do
  have "$t" && kv "$t" "$("$t" --version 2>/dev/null | head -1)"
done
have mpicxx && kv "mpicxx wraps" "$(mpicxx -show 2>/dev/null | cut -c1-120)"
have python3 && kv "python3 packages" "$(python3 - <<'PY' 2>/dev/null
from importlib.metadata import version, PackageNotFoundError
out = []
for n in ("numpy","scipy","numba","mpi4py","pandas","matplotlib","polars","jax","torch","cupy"):
    try: out.append(f"{n} {version(n)}")
    except PackageNotFoundError: pass
print(", ".join(out) or "none of the usual stack")
PY
)"
have python3 && kv "python3 interpreters on PATH" "$(compgen -c 'python3.' 2>/dev/null | sort -uV | tr '\n' ' ')"
have python3 && kv "numpy BLAS" "$(python3 -c 'import numpy,sys; d=numpy.__config__.show(mode="dicts") if hasattr(numpy.__config__,"show") else {}; print(d.get("Build Dependencies",{}).get("blas",{}).get("name","<unknown>"))' 2>/dev/null)"
PROF=""; for t in perf gdb lldb valgrind nsys vtune ncu; do have "$t" && PROF="$PROF $t"; done
kv "profilers/debuggers" "${PROF:- none}"
have module && kv "loaded modules" "$( (module list) 2>&1 | tr '\n' ' ' | cut -c1-300)"

sec "SCHEDULER"
if have sinfo; then
  kv "slurm" "$(sinfo --version 2>/dev/null)"
  kv "cluster" "$(scontrol show config 2>/dev/null | awk -F= '/ClusterName/{gsub(/ /,"",$2); print $2}')"
  kv "accounts" "$(sacctmgr -nP show assoc user="$USER" format=Account,Partition,QOS 2>/dev/null | paste -sd'; ' -)"
  printf '\nPartitions:\n\n```\n'
  sinfo -o '%20P %5D %10c %12m %20G %12l %10a' 2>/dev/null
  printf '```\n\nIdle nodes now:\n\n```\n'
  sinfo -t idle -o '%20P %6D %N' 2>/dev/null | head -20
  printf '```\n'
else
  kv "scheduler" "none detected (bare machine)"
fi

sec "FILESYSTEM"
kv "HOME" "$HOME"
kv "cwd filesystem" "$(df -hT . 2>/dev/null | awk 'NR==2{print $2" on "$7}' || df -h . | awk 'NR==2{print $6}')"
for d in /gpfs/home/"$USER" /gpfs/scratch/"$USER" /scratch /tmp /local; do
  [ -d "$d" ] && kv "path $d" "exists, $(df -h "$d" 2>/dev/null | awk 'NR==2{print $4" free"}')"
done
have mmlsquota && printf '\nQuota:\n\n```\n%s\n```\n' "$(mmlsquota 2>/dev/null)"

sec "POLICY AND GUARDRAILS"
echo "- <hand-written: resource cap, forbidden actions, confirm-before>"
sec "QUIRKS"
echo "- <hand-written>"
sec "OPEN / UNVERIFIED"
echo "- <anything above that printed <unavailable>>"

# NOTE: run remote probes through a LOGIN shell so ~/.bash_profile module loads apply:
#   ssh login 'bash -lc "bash -s"' < probe.sh > ~/env/login.md
# A plain `ssh host 'bash -s'` is non-interactive and non-login: modules are not
# loaded, so slurm and the moduled compiler will be invisible.
