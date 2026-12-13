case $- in *i*) ;; *) return ;; esac

export -n CDPATH 2>/dev/null
CDPATH=".:$HOME:$HOME/Desktop/saajid:$HOME/Desktop:$HOME/Downloads"
HISTFILE=$HOME/.bash_history HISTCONTROL=ignoreboth:erasedups HISTSIZE=100000 HISTFILESIZE=100000 HISTTIMEFORMAT='%F %T '
shopt -s histappend cmdhist lithist checkwinsize interactive_comments
export GLOBIGNORE=".:.."
[[ -n ${BASH_COMPLETION_VERSINFO-} || ! -r /usr/share/bash-completion/bash_completion ]] || . /usr/share/bash-completion/bash_completion
bind 'set completion-ignore-case on' 'set show-all-if-ambiguous on' 'set menu-complete-display-prefix on'
# Quoted insertion prevents the space macro from invoking itself.
bind '"\t": menu-complete' '"\e[Z": menu-complete-backward' '"\C-xa": alias-expand-line' '" ": "\C-xa\C-v "'

eval "$(SHELL=/bin/sh lesspipe)"
case "$TERM" in xterm-color|*-256color) color_prompt=yes;; esac
if [ "$color_prompt" = yes ]; then PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
else PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '; fi
unset color_prompt force_color_prompt
case "$TERM" in xterm*|rxvt*) PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1";; esac
test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
export NVM_DIR="$HOME/.nvm"; [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"
if [[ ${PROMPT_COMMAND[*]-} != *'_shell_prompt'* ]]; then PROMPT_COMMAND+=(_shell_prompt); fi

alias ls='ls -h --color=auto' la='ls -A' lt='ls -lAtr' ll='ls -CF'
alias grep='grep --color=auto' fgrep='fgrep --color=auto' egrep='egrep --color=auto'
alias p='python3' p1='t1 python3' l='latexmk -quiet -pdf -pvc' gc='g++ -std=c++23' gr='grep -ir --color=auto'
alias ..='cd ..' ...='cd ../..' o='xdg-open' oo='xdg-open .' co='count'
alias s='ssh login' sm='ssh milan'
alias sl='ssh leibniz' sd='ssh debroglie' sr='ssh ruishi'
alias sla='ssh landau'
alias ca='cd ~/Desktop/saajid' rmi='command rm -i' b='~/.bashrc' venv='source ~/.venvs/myenv/bin/activate'
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'
alias duckf='find . -xdev -type f | cut -d "/" -f 2 | sort | uniq -c | sort -nr | head -n 84'
alias t='cd /home/gibbs/Desktop/.Trash-1000/files'

unalias v c so g ducks ducka rm slen sle vpn 2>/dev/null; unset -f sl 2>/dev/null

md() { (( $# == 1 )) || { printf '%s\n' 'usage: md DIR' >&2; return 2; }; mkdir -p -- "$1" || return; case $1 in /*) cd -- "$1";; *) cd -- "./$1";; esac; }
v() { if [[ ${1-} == b ]]; then shift; set -- "$HOME/.bashrc" "$@"; fi; command vim "$@"; }
c() { if [[ ${1-} == b ]]; then shift; set -- "$HOME/.bashrc" "$@"; fi; command cat "$@"; }
so() { if [[ ${1-} == b ]]; then shift; set -- "$HOME/.bashrc" "$@"; fi; builtin source "$@"; }
f() { local pattern=$1; shift || return; local -a matches; mapfile -d '' -t matches < <(find . -path "*/$pattern" -print0); (( ${#matches[@]} )) || return; /bin/ls -ldt -- "${matches[@]}"; }
g() { local src=$1; shift || return; [[ ${1-} == -- ]] && shift; command g++ -std=c++23 -Wall -Wextra -Wpedantic "$src" -o ./a.out && ./a.out "$@"; }
gd() { local src=$1; shift || return; [[ ${1-} == -- ]] && shift; command g++ -std=c++23 -Wall -Wextra -Wpedantic -O1 -g -fno-omit-frame-pointer -D_GLIBCXX_ASSERTIONS -Wshadow -Wconversion -Wsign-conversion -Wnull-dereference -Wformat=2 -Wimplicit-fallthrough -Wold-style-cast -fsanitize=undefined "$src" -o ./a.out && ./a.out "$@"; }
ga() { local src=$1; shift || return; [[ ${1-} == -- ]] && shift; command g++ -std=c++23 -Wall -Wextra -Wpedantic -O1 -g -fno-omit-frame-pointer -D_GLIBCXX_ASSERTIONS -Wshadow -Wconversion -Wsign-conversion -Wnull-dereference -Wformat=2 -Wimplicit-fallthrough -Wold-style-cast -fsanitize=address,undefined "$src" -o ./a.out && ./a.out "$@"; }
go() { local src=$1; shift || return; [[ ${1-} == -- ]] && shift; command g++ -std=c++23 -Wall -Wextra -Wpedantic -O3 -DNDEBUG "$src" -o ./a.out && ./a.out "$@"; }
ma() { /usr/local/MATLAB/R2024b/bin/matlab -batch "$1"; }
lo() { xdg-open http://localhost:8080; python3 -m http.server 8080; }
se() { scp -r "$1" "login:$1"; }
sf() { scp -r "login:$1" "$1"; }
semi() { scp -r "$1" "milan:$1"; }
sfmi() { scp -r "milan:$1" "$1"; }
sft() { scp -r "milan:/gpfs/scratch/saachowdhury/$1" "$1"; }
sede() { scp -r "$1" "debroglie:/home/debroglie/Desktop/Saajid/$1"; }
sfde() { scp -r "debroglie:/home/debroglie/Desktop/Saajid/$1" "$1"; }
sele() { scp -r "$1" "leibniz:$1"; }
sfle() { scp -r "leibniz:$1" "$1"; }
count() { find "${1:-.}" -type f -print0 | tr -cd '\0' | wc -c; }
ducks() ( shopt -s dotglob nullglob; local -a items=("${1:-.}"/*); (( ${#items[@]} )) || items=("${1:-.}"); du -cksh -- "${items[@]}" | sort -hr | head -n 50; )
ducka() { du -ckah -- "${1:-.}" | sort -hr | head -n 50; }
t1() { MKL_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 NUMEXPR_NUM_THREADS=1 OMP_NUM_THREADS=1 BLIS_NUM_THREADS=1 command "$@"; }
vpn() { if ! command -v globalprotect >/dev/null; then bash "$HOME/Downloads/globalprotect-setup/install.sh" || return; fi; systemctl --user restart gpa.service && globalprotect connect --portal vpn.stonybrook.edu && globalprotect show --status; }
_shell_prompt() { local status=$?; history -a; history -n; _auto_venv_chpwd; return "$status"; }
wl() { local p; p=$(realpath -- "$1") || return; printf '`%s`\n' "$p"; }

recent() {
    local -a roots=("$@") newest; (( ${#roots[@]} )) || roots=("$HOME")
    mapfile -d '' -t newest < <(find "${roots[@]}" -xdev -type f -user "$USER" -printf '%T@ %p\0' 2>/dev/null | sort -z -n -r | head -z -n 84 | cut -z -d ' ' -f 2-)
    (( ${#newest[@]} )) && /bin/ls -lAtr -- "${newest[@]}"
}
mann() (
    trap 'exit 130' INT
    local pattern=$1; shift || return
    local page name section file base result exact exact_file rc matches remaining total=0 limit=100
    local -a roots candidates ordered preferred=(bash sh find grep sed awk sort xargs ssh scp git python3 gcc make) sections=(1 8 2 3 5 7 4 6 9 n l)
    local -A seen=()
    command grep -q -- "$pattern" /dev/null; rc=$?; (( rc == 2 )) && return 2
    exact=$(man -w -- "$pattern" 2>/dev/null | head -n 1)
    IFS=: read -r -a roots <<< "$(manpath)"
    mapfile -t candidates < <(find "${roots[@]}" -type f -print0 2>/dev/null | xargs -0 -r -P 8 -n 128 zgrep -il -- "$pattern" 2>/dev/null)
    exact_file=${exact##*/}; exact_file=${exact_file%.gz}
    if [[ -n $exact_file ]]; then
        for page in "${candidates[@]}"; do file=${page##*/}; file=${file%.gz}; if [[ $file == "$exact_file" && -z ${seen[$file]-} ]]; then ordered+=("$page"); seen[$file]=1; fi; done
    fi
    for name in "${preferred[@]}"; do
        for page in "${candidates[@]}"; do file=${page##*/}; file=${file%.gz}; base=${file%.*}; if [[ $base == "$name" && -z ${seen[$file]-} ]]; then ordered+=("$page"); seen[$file]=1; fi; done
    done
    for section in "${sections[@]}"; do
        for page in "${candidates[@]}"; do file=${page##*/}; file=${file%.gz}; if [[ ${file##*.} == "$section"* && -z ${seen[$file]-} ]]; then ordered+=("$page"); seen[$file]=1; fi; done
    done
    for page in "${candidates[@]}"; do file=${page##*/}; file=${file%.gz}; if [[ -z ${seen[$file]-} ]]; then ordered+=("$page"); seen[$file]=1; fi; done
    for page in "${ordered[@]}"; do
        remaining=$(( limit - total ))
        result=$(man -P cat "$page" 2>/dev/null | col -b | command grep -in -m "$remaining" -C 1 -- "$pattern")
        rc=$?; (( rc == 130 )) && return 130
        [[ -n $result ]] || continue
        printf '===== %s =====\n%s\n' "$page" "$result"
        matches=$(printf '%s\n' "$result" | command grep -Ec '^[[:space:]]*[0-9]+:')
        if (( total += matches, total >= limit )); then printf '%s\n' 'mann: stopped after 100 matches; use a narrower search for more.' >&2; return 0; fi
    done
    return 0
)
rm() {
    local arg remaining parsing_options=1 verbose=0; local -a files=()
    for arg in "$@"; do
        if (( parsing_options )) && [[ $arg == -- ]]; then parsing_options=0
        elif (( parsing_options )) && [[ $arg == --force || $arg == --recursive || $arg == --interactive || $arg == --dir ]]; then continue
        elif (( parsing_options )) && [[ $arg == --verbose ]]; then verbose=1
        elif (( parsing_options )) && [[ $arg == --* ]]; then printf 'rm: unsupported option for Trash: %s\n' "$arg" >&2; return 2
        elif (( parsing_options )) && [[ $arg == -?* ]]; then
            [[ $arg == *v* ]] && verbose=1
            remaining=${arg#-}; remaining=${remaining//[dfiIRrv]/}
            [[ -n $remaining ]] && { printf 'rm: unsupported option for Trash: %s\n' "$arg" >&2; return 2; }
        else files+=("$arg"); fi
    done
    (( ${#files[@]} )) || { printf '%s\n' 'usage: rm [options] <path>...' >&2; return 2; }
    gio trash -- "${files[@]}" || return
    (( verbose )) && printf 'trashed %s\n' "${files[@]}"
    return 0
}
_auto_venv_chpwd() {
    [[ ${_AUTO_VENV_PWD-} == "$PWD" ]] && return
    _AUTO_VENV_PWD=$PWD; local directory=$PWD target=
    while [[ $directory != / && ! -f $directory/.venv/bin/activate ]]; do directory=${directory%/*}; directory=${directory:-/}; done
    [[ -f $directory/.venv/bin/activate ]] && target=$directory/.venv
    if [[ -n ${_AUTO_VENV-} && ${VIRTUAL_ENV-} != "$_AUTO_VENV" ]]; then unset _AUTO_VENV; fi
    # Directory changes only replace environments activated by this hook.
    if [[ -n ${VIRTUAL_ENV-} && -z ${_AUTO_VENV-} ]]; then return; fi
    if [[ -n $target && ${VIRTUAL_ENV-} != "$target" ]]; then
        [[ -n ${_AUTO_VENV-} ]] && deactivate
        if source "$target/bin/activate"; then _AUTO_VENV=$target; fi
    elif [[ -z $target && -n ${_AUTO_VENV-} ]]; then
        deactivate; unset _AUTO_VENV
    fi
}
tree() (
    shopt -s nullglob; local show_hidden=0
    [[ ${1-} == -a ]] && { show_hidden=1; shift; }
    local directory=${1:-.}
    [[ -d $directory ]] || { printf 'tree: not a directory: %s\n' "$directory" >&2; return 1; }
    _tree_walk "$directory" '' "$show_hidden"
)
_tree_walk() {
    local directory=$1 prefix=$2 show_hidden=$3 path name branch child_prefix; local -a items
    if (( show_hidden )); then shopt -s dotglob; else shopt -u dotglob; fi
    items=("$directory"/*); local total=${#items[@]} index=0
    for path in "${items[@]}"; do
        (( ++index )); name=${path##*/}
        if (( index == total )); then branch='└── '; child_prefix="${prefix}    "; else branch='├── '; child_prefix="${prefix}│   "; fi
        if [[ -d $path ]]; then
            printf '%s%s%s/\n' "$prefix" "$branch" "$name"; [[ -L $path ]] || _tree_walk "$path" "$child_prefix" "$show_hidden"
        else printf '%s%s%s\n' "$prefix" "$branch" "$name"; fi
    done
}
q() {
    local d=${1:-/home/gibbs/Desktop/saajid} n=${2:-Saajid} m u a g q l
    local -a h; read -r m _ < <(du -sk -- "$d")
    read -r u a < <(df -Pk -- "$d" | awk 'NR==2 {print $3,$4}')
    ((g=u-m, l=u+a, q=l-g))
    mapfile -t h < <(numfmt --from-unit=1024 --to=iec --round=nearest --format='%.2f' "$m" "$g" "$q" "$l")
    printf '%-10s %-10s %-10s %-10s\n' "$n" group quota limit "${h[@]}"
}
