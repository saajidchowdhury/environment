case $- in *i*) ;; *) return ;; esac
HISTSIZE=100000 HISTFILESIZE=100000 HISTCONTROL=ignoreboth:erasedups HISTTIMEFORMAT=${HISTTIMEFORMAT-'%F %T  '}
shopt -s histappend cmdhist lithist checkwinsize
bind 'set completion-ignore-case on'; bind 'set show-all-if-ambiguous on'; bind 'set menu-complete-display-prefix on'
bind '"\t": menu-complete'; bind '"\e[Z": menu-complete-backward'; bind '"\C-xa": alias-expand-line'
[[ -n ${BASH_COMPLETION_VERSINFO-} || ! -r /usr/share/bash-completion/bash_completion ]] || . /usr/share/bash-completion/bash_completion
export -n CDPATH 2>/dev/null; CDPATH=".:$HOME:$HOME/Dropbox/acode:$HOME/Dropbox/aasbu/asummer2026:$HOME/Dropbox:$HOME/Downloads"
case " ${LESS-} " in *" -I "*) ;; *) export LESS="${LESS:+$LESS }-I" ;; esac
_gxx_warn=(-std=c++23 -Wall -Wextra -Wpedantic)
_gxx_debug=(-O1 -g -fno-omit-frame-pointer -D_GLIBCXX_ASSERTIONS -Wshadow -Wconversion -Wsign-conversion -Wnull-dereference -Wformat=2 -Wimplicit-fallthrough -Wold-style-cast)
case $(declare -p PROMPT_COMMAND 2>/dev/null) in 'declare -a'*) [[ " ${PROMPT_COMMAND[*]} " == *" _bashrc_prompt "* ]] || PROMPT_COMMAND=(_bashrc_prompt "${PROMPT_COMMAND[@]}") ;; *) case ";${PROMPT_COMMAND-};" in *';_bashrc_prompt;'*) ;; *) PROMPT_COMMAND="_bashrc_prompt${PROMPT_COMMAND:+;$PROMPT_COMMAND}" ;; esac ;; esac
alias ls='ls -h --color=auto'
alias la='ls -A'
alias lt='ls -lAtr'
alias gr='grep -r --color=auto'
alias ..='cd ..'
alias ...='cd ../..'
alias p='python3'
alias p1='t1 python3'
alias l='latexmk -quiet -pdf -pvc'
alias lo='xdg-open http://localhost:8080; python3 -m http.server 8080'
alias o='xdg-open'
alias oo='xdg-open .'
alias b='vim ~/.bashrc'
alias co='count'
alias s='ssh login'
alias sm='ssh milan'
alias sgi='ssh gibbs'
alias sle='ssh leibniz'
alias sla='ssh landau'
alias sd='ssh debroglie'
alias smac='ssh macbook'
alias vpn='systemctl --user restart gpa.service && globalprotect connect --portal vpn.stonybrook.edu'
alias t='cd /home/saajidchowdhury/.local/share/Trash/files'
unalias md v c so f count ducks ducka recent t1 ma pb pp g gd ga go sf sfmi sft se semi seg sfg mann rm tree 2>/dev/null

md() { (( $# == 1 )) || { echo 'usage: md DIR' >&2; return 2; }; mkdir -p -- "$1" || return; case $1 in /*) cd -- "$1";; *) cd -- "./$1";; esac; }
v() { [[ ${1-} == b ]] && { shift; set -- "$HOME/.bashrc" "$@"; }; command vim "$@"; }
c() { [[ ${1-} == b ]] && { shift; set -- "$HOME/.bashrc" "$@"; }; command cat -- "$@"; }
so() { [[ ${1-} == b ]] && { shift; set -- "$HOME/.bashrc" "$@"; }; builtin source "$@"; }
f() { (( $# )) || { echo 'usage: f PATTERN' >&2; return 2; }; local -a m; mapfile -d '' -t m < <(find . -name "$1" -print0 2>/dev/null); (( ${#m[@]} )) && /bin/ls -ldt -- "${m[@]}"; }
count() { find -- "${1:-.}" -type f -print0 2>/dev/null | tr -cd '\0' | wc -c; }
ducks() ( shopt -s dotglob nullglob; local -a i=("${1:-.}"/*); (( ${#i[@]} )) || i=("${1:-.}"); du -csh -- "${i[@]}" | sort -hr | head -n 50 )
ducka() { du -ah -- "${1:-.}" | sort -hr | head -n 50; }
recent() { find "${@:-$HOME}" -xdev -type f -user "$USER" -printf '%T@ %p\0' 2>/dev/null | sort -z -nr | head -z -n 50 | cut -z -d' ' -f2- | xargs -0 -r /bin/ls -lAtr --; }
t1() { (( $# )) || { echo 'usage: t1 COMMAND [ARG...]' >&2; return 2; }; MKL_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 NUMEXPR_NUM_THREADS=1 OMP_NUM_THREADS=1 BLIS_NUM_THREADS=1 command "$@"; }
ma() { (( $# == 1 )) || { echo 'usage: ma SCRIPT' >&2; return 2; }; command -v matlab >/dev/null || { echo 'ma: matlab is not installed' >&2; return 127; }; command matlab -batch "$1"; }
pb() { if [[ -n ${WAYLAND_DISPLAY-} ]] && command -v wl-copy >/dev/null; then command wl-copy >/dev/null; elif command -v xclip >/dev/null; then command xclip -selection clipboard; else echo 'pb: install wl-clipboard (Wayland) or xclip (X11)' >&2; return 127; fi; }
pp() { if [[ -n ${WAYLAND_DISPLAY-} ]] && command -v wl-paste >/dev/null; then command wl-paste -n; elif command -v xclip >/dev/null; then command xclip -selection clipboard -o; else echo 'pp: install wl-clipboard (Wayland) or xclip (X11)' >&2; return 127; fi; }
g() { local s=${1-}; [[ -n $s ]] || { echo 'usage: g SOURCE [--] [ARG...]' >&2; return 2; }; shift; [[ ${1-} == -- ]] && shift; command g++ "${_gxx_warn[@]}" "$s" -o ./a.out && ./a.out "$@"; }
gd() { local s=${1-}; [[ -n $s ]] || { echo 'usage: gd SOURCE [--] [ARG...]' >&2; return 2; }; shift; [[ ${1-} == -- ]] && shift; command g++ "${_gxx_warn[@]}" "${_gxx_debug[@]}" -fsanitize=undefined "$s" -o ./a.out && ./a.out "$@"; }
ga() { local s=${1-}; [[ -n $s ]] || { echo 'usage: ga SOURCE [--] [ARG...]' >&2; return 2; }; shift; [[ ${1-} == -- ]] && shift; command g++ "${_gxx_warn[@]}" "${_gxx_debug[@]}" -fsanitize=address,undefined "$s" -o ./a.out && ./a.out "$@"; }
go() { local s=${1-}; [[ -n $s ]] || { echo 'usage: go SOURCE [--] [ARG...]' >&2; return 2; }; shift; [[ ${1-} == -- ]] && shift; command g++ "${_gxx_warn[@]}" -O3 -DNDEBUG "$s" -o ./a.out && ./a.out "$@"; }
_ssh_user() { ssh -G "$1" 2>/dev/null | awk '/^user /{print $2; exit}'; }
sf() { (( $# == 1 )) || { echo 'usage: sf PATH' >&2; return 2; }; scp -r "seawulf:$1" "$1"; }
sfmi() { (( $# == 1 )) || { echo 'usage: sfmi PATH' >&2; return 2; }; scp -r "milan:$1" "$1"; }
sft() { (( $# == 1 )) || { echo 'usage: sft PATH' >&2; return 2; }; local u; u=$(_ssh_user seawulf); [[ -n $u ]] || { echo 'sft: no user for ssh host "seawulf"' >&2; return 1; }; scp -r "seawulf:/gpfs/scratch/$u/$1" "$1"; }
se() { (( $# == 1 )) || { echo 'usage: se PATH' >&2; return 2; }; scp -r "$1" "seawulf:$1"; }
semi() { (( $# == 1 )) || { echo 'usage: semi PATH' >&2; return 2; }; scp -r "$1" "milan:$1"; }
seg() { (( $# == 1 )) || { echo 'usage: seg PATH' >&2; return 2; }; scp -r "$1" "gibbs:/home/gibbs/Desktop/saajid/$1"; }
sema() { (( $# == 1 )) || { echo 'usage: sema PATH' >&2; return 2; }; scp -r "$1" "macbook:$1"; }
sfg() { (( $# == 1 )) || { echo 'usage: sfg PATH' >&2; return 2; }; scp -r "gibbs:/home/gibbs/Desktop/saajid/$1" "$1"; }
_bashrc_prompt() { local s=$?; builtin history -a; builtin history -n; _auto_venv; return "$s"; }
tree() ( shopt -s nullglob; [[ ${1-} == -a ]] && { shift; shopt -s dotglob; }; (( $# <= 1 )) || { echo 'usage: tree [-a] [DIR]' >&2; return 2; }; [[ -d ${1:-.} ]] || { echo "tree: not a directory: ${1:-.}" >&2; return 1; }; _tree_walk "${1:-.}" '' )
wl() { local p; p=$(realpath -- "$1") || return; printf '`%s`' "$p" | wl-copy; }

_tree_walk() {
    local d=$1 pre=$2 p n br cp; local -a i=("$d"/*); local tot=${#i[@]} k=0
    for p in "${i[@]}"; do
        n=${p##*/}; (( ++k == tot )) && { br='└── '; cp="$pre    "; } || { br='├── '; cp="$pre│   "; }
        if [[ -d $p ]]; then printf '%s%s%s/\n' "$pre" "$br" "$n"; [[ -L $p ]] || _tree_walk "$p" "$cp"
        else printf '%s%s%s\n' "$pre" "$br" "$n"; fi
    done
}
_auto_venv() {
    [[ $PWD == "${_AUTO_VENV_PWD-}" ]] && return
    _AUTO_VENV_PWD=$PWD; local d=$PWD t=
    while :; do [[ -f $d/.venv/bin/activate ]] && { t=$d/.venv; break; }; [[ -z $d ]] && break; d=${d%/*}; done
    if [[ -n $t ]]; then
        [[ ${VIRTUAL_ENV-} == "$t" ]] && return
        if [[ -n ${_AUTO_VENV-} && ${VIRTUAL_ENV-} == "$_AUTO_VENV" ]]; then deactivate >/dev/null 2>&1; unset _AUTO_VENV
        elif [[ -n ${VIRTUAL_ENV-} ]]; then return; fi
        source "$t/bin/activate" >/dev/null 2>&1 && _AUTO_VENV=${VIRTUAL_ENV:-$t}
    elif [[ -n ${_AUTO_VENV-} && ${VIRTUAL_ENV-} == "$_AUTO_VENV" ]]; then deactivate >/dev/null 2>&1; unset _AUTO_VENV; fi
}
rm() {
    local a r parse=1 verb=0 st=0 t; local -a files o
    for a in "$@"; do
        if (( parse )); then case $a in
            --) parse=0; continue;;
            --force|--recursive|--interactive|--dir) continue;;
            --verbose) verb=1; continue;;
            --*) echo "rm: unsupported option for Trash: $a" >&2; return 2;;
            -?*) [[ $a == *v* ]] && verb=1; r=${a#-}; r=${r//[dfiIRrv]/}
                 [[ -n $r ]] && { echo "rm: unsupported option for Trash: $a" >&2; return 2; }; continue;;
        esac; fi
        files+=("$a")
    done
    (( ${#files[@]} )) || { echo 'usage: rm [-dfiIrRv] [--] PATH...' >&2; return 2; }
    if command -v gio >/dev/null; then
        for t in "${files[@]}"; do [[ $t == -* ]] && t=./$t
            if command gio trash -- "$t"; then (( verb )) && echo "rm: trashed '$t'"; else st=1; fi
        done; return "$st"
    elif command -v trash-put >/dev/null; then (( verb )) && o=(-v); command trash-put "${o[@]}" -- "${files[@]}"; return; fi
    echo 'rm: no Trash backend (need gio or trash-put); nothing deleted. Use "command rm" to delete permanently.' >&2; return 127
}
mann() {
    (( $# )) || { echo 'usage: mann PATTERN' >&2; return 2; }
    local t; for t in man manpath col zgrep; do command -v "$t" >/dev/null || { echo "mann: $t is required but not installed" >&2; return 127; }; done
    local p=$1 raw page file rank result rc n exact total=0 limit=100
    local -a roots ordered pref=(bash builtins readline find grep sed gawk awk sort xargs tar rsync ssh scp ssh_config git python3 gcc g++ make cmake gdb vim)
    local -A seen key
    grep -q -- "$p" /dev/null 2>/dev/null; (( $? == 2 )) && { echo "mann: invalid pattern: $p" >&2; return 2; }
    n=0; for t in "${pref[@]}"; do key[$t]=$((++n)); done
    n=100; for t in 1 8 2 3 5 7 4 6 9 n l; do key[.$t]=$((++n)); done
    exact=$(man -w -- "$p" 2>/dev/null | head -n1); exact=${exact##*/}; exact=${exact%.gz}
    IFS=: read -ra roots <<< "$(manpath 2>/dev/null)"
    (( ${#roots[@]} )) || { echo 'mann: manpath is empty' >&2; return 1; }
    raw=$(find "${roots[@]}" -type f -print0 2>/dev/null | xargs -0 -r -P8 -n128 zgrep -il -- "$p" 2>/dev/null); rc=$?
    (( rc == 130 )) && return 130
    while IFS= read -r page; do
        [[ -n $page ]] || continue; file=${page##*/}; file=${file%.gz}; [[ -n ${seen[$file]-} ]] && continue; seen[$file]=1
        t=${file##*.}; [[ $file == "$exact" ]] && rank=0 || rank=${key[${file%.*}]:-${key[.${t:0:1}]:-999}}
        ordered+=("$rank $page")
    done <<< "$raw"
    (( ${#ordered[@]} )) || return 0
    while IFS= read -r page; do
        page=${page#* }
        result=$(man -P cat "$page" 2>/dev/null | col -b | grep -in -m $((limit-total)) -C1 -- "$p"); rc=$?
        (( rc == 130 )) && return 130
        [[ -n $result ]] || continue
        printf '===== %s =====\n%s\n' "$page" "$result"
        total=$(( total + $(grep -Ec '^[[:space:]]*[0-9]+:' <<< "$result") ))
        (( total >= limit )) && { echo "mann: stopped after $limit matches; use a narrower search for more." >&2; return 0; }
    done < <(printf '%s\n' "${ordered[@]}" | sort -n -s -k1,1)
}
