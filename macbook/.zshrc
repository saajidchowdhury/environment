CDPATH=".:$HOME:$HOME/Library/CloudStorage/Dropbox/acode:$HOME/Library/CloudStorage/Dropbox/aasbu/asummer2026:$HOME/Library/CloudStorage/Dropbox:$HOME/Downloads"
setopt INTERACTIVE_COMMENTS EXTENDED_HISTORY SHARE_HISTORY HIST_EXPIRE_DUPS_FIRST \
  HIST_IGNORE_DUPS HIST_IGNORE_ALL_DUPS HIST_FIND_NO_DUPS HIST_SAVE_NO_DUPS \
  HIST_REDUCE_BLANKS
HISTFILE=${ZDOTDIR:-$HOME}/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
autoload -Uz compinit add-zsh-hook
_history_save_deduplicated() { fc -W "$HISTFILE"; }
add-zsh-hook zshexit _history_save_deduplicated
compinit
_expand_alias_space() { zle _expand_alias; zle self-insert; }
zle -N _expand_alias_space
bindkey ' ' _expand_alias_space
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
alias ls='ls -h --color=auto'
alias la='ls -A'
alias lt='ls -lAtr'
alias p='python3'
alias p1='t1 python3'
alias l='latexmk -quiet -pdf -pvc'
alias gr='grep -ir --color=auto'
alias sw='swift'
alias lo='open http://localhost:8080; python3 -m http.server 8080'
alias ..='cd ..'
alias ...='cd ../..'
alias o='open'
alias oo='open .'
alias pb='pbcopy'
alias pp='pbpaste'
alias co='count'
alias s='ssh login'
alias sm='ssh milan'
alias sgi='ssh gibbs'
alias sle='ssh leibniz'
alias sla='ssh landau'
alias sd='ssh debroglie'
alias slen='ssh lenovo'
alias sr='ssh ruishi'

md() { mkdir -p "$1" && cd "$1"; }
v() { if [[ ${1-} == z ]]; then shift; set -- "$HOME/.zshrc" "$@"; fi; command vim "$@"; } # z means ~/.zshrc in v z, c z, and so z.
c() { if [[ ${1-} == z ]]; then shift; set -- "$HOME/.zshrc" "$@"; fi; command cat "$@"; }
so() { if [[ ${1-} == z ]]; then shift; set -- "$HOME/.zshrc" "$@"; fi; builtin source "$@"; }
f() { local pattern=$1; shift || return; local -a matches=(**/${~pattern}(DN)); (( ${#matches} )) || return; /bin/ls -ldt -- "${matches[@]}"; }
g() { local src=$1; shift || return; [[ ${1-} == -- ]] && shift; command g++ -std=c++23 -Wall -Wextra -Wpedantic "$src" -o ./a.out && ./a.out "$@"; }
gd() { local src=$1; shift || return; [[ ${1-} == -- ]] && shift; command g++ -std=c++23 -Wall -Wextra -Wpedantic -O1 -g -fno-omit-frame-pointer -D_LIBCPP_HARDENING_MODE=_LIBCPP_HARDENING_MODE_DEBUG -Wshadow -Wconversion -Wsign-conversion -Wnull-dereference -Wformat=2 -Wimplicit-fallthrough -Wold-style-cast -fsanitize=undefined "$src" -o ./a.out && ./a.out "$@"; }
ga() { local src=$1; shift || return; [[ ${1-} == -- ]] && shift; command g++ -std=c++23 -Wall -Wextra -Wpedantic -O1 -g -fno-omit-frame-pointer -D_LIBCPP_HARDENING_MODE=_LIBCPP_HARDENING_MODE_DEBUG -Wshadow -Wconversion -Wsign-conversion -Wnull-dereference -Wformat=2 -Wimplicit-fallthrough -Wold-style-cast -fsanitize=address,undefined "$src" -o ./a.out && MallocNanoZone=0 ./a.out "$@"; }
go() { local src=$1; shift || return; [[ ${1-} == -- ]] && shift; command g++ -std=c++23 -Wall -Wextra -Wpedantic -O3 -DNDEBUG "$src" -o ./a.out && ./a.out "$@"; }
ma() { /Applications/MATLAB_R2024a.app/bin/matlab -batch "$1"; }
se() { scp -r "$1" "login:$1"; }
sf() { scp -r "login:$1" "$1"; }
semi() { scp -r "$1" "milan:$1"; }
sfmi() { scp -r "milan:$1" "$1"; }
sft() { scp -r "milan:/gpfs/scratch/saachowdhury/$1" "$1"; }
seg() { scp -r "$1" "gibbs:/home/gibbs/Desktop/saajid/$1"; }
sfg() { scp -r "gibbs:/home/gibbs/Desktop/saajid/$1" "$1"; }
sede() { scp -r "$1" "debroglie:/home/debroglie/Desktop/Saajid/$1"; }
sfde() { scp -r "debroglie:/home/debroglie/Desktop/Saajid/$1" "$1"; }
sele() { scp -r "$1" "leibniz:$1"; }
sfle() { scp -r "leibniz:$1" "$1"; }
selen() { scp -r "$1" "lenovo:$1"; }
count() { find "${1:-.}" -type f -print0 | tr -cd '\0' | wc -c; }
ducks() { local -a items=(./*(DN)); du -csh -- "${items[@]}" | sort -hr | head -n 50; }
ducka() { du -ah -- "${1:-.}" | sort -hr | head -n 50; }
t1() { MKL_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 NUMEXPR_NUM_THREADS=1 OMP_NUM_THREADS=1 BLIS_NUM_THREADS=1 command "$@"; }
wl() { print -rn -- "\`${1:A}\`" | pbcopy; }

recent() {
  emulate -L zsh
  local -a roots newest
  (( $# )) && roots=("$@") || roots=("$HOME")
  newest=("${(@0)$(/usr/bin/find -x "${roots[@]}" -type f -user "$USER" -print0 2>/dev/null | /usr/bin/perl -0ne '
    chomp; @stat = stat($_); next unless @stat;
    push @files, [$stat[9], $_];
    @files = sort { $b->[0] <=> $a->[0] } @files;
    pop @files if @files > 84;
    END { for (reverse @files) { print $_->[1], "\0" } }
  ')}")
  newest=("${(@)newest:#}")
  (( ${#newest} )) && /bin/ls -lAtr -- "${newest[@]}"
}
mann() {
  emulate -L zsh
  setopt LOCAL_TRAPS
  trap 'return 130' INT
  local pattern=$1; shift || return
  local raw page name section file base result exact exact_file mann_rc matches remaining total=0 limit=100
  local -a candidates ordered preferred=(zshbuiltins zshmisc zshexpn zshoptions zshparam zshcontrib zshcompsys zshmodules zsh man bash sh find grep sed awk sort xargs ssh scp git python3 clang make) sections=(1 8 2 3 5 7 4 6 9 n l)
  local -A seen
  grep -q -- "$pattern" /dev/null; mann_rc=$?
  (( mann_rc == 2 )) && return 2
  exact=$(man -w -- "$pattern" 2>/dev/null | head -n 1)
  raw=$(find ${(s/:/)$(manpath)} -type f -print0 2>/dev/null | xargs -0 -P 8 -n 128 zgrep -il -- "$pattern" 2>/dev/null); mann_rc=$?
  (( mann_rc == 130 )) && return 130
  candidates=("${(@f)raw}"); candidates=("${(@)candidates:#}")
  exact_file=${exact:t}; exact_file=${exact_file%.gz}
  if [[ -n $exact_file ]]; then
    for page in "${candidates[@]}"; do
      file=${page:t}; file=${file%.gz}
      [[ $file == $exact_file && -z ${seen[$file]-} ]] && { ordered+=("$page"); seen[$file]=1; }
    done
  fi
  for name in "${preferred[@]}"; do
    for page in "${candidates[@]}"; do
      file=${page:t}; file=${file%.gz}; base=${file%.*}
      [[ $base == $name && -z ${seen[$file]-} ]] && { ordered+=("$page"); seen[$file]=1; }
    done
  done
  for section in "${sections[@]}"; do
    for page in "${candidates[@]}"; do
      file=${page:t}; file=${file%.gz}
      [[ ${file:e} == ${section}* && -z ${seen[$file]-} ]] && { ordered+=("$page"); seen[$file]=1; }
    done
  done
  for page in "${candidates[@]}"; do file=${page:t}; file=${file%.gz}; [[ -z ${seen[$file]-} ]] && { ordered+=("$page"); seen[$file]=1; }; done
  for page in "${ordered[@]}"; do
    remaining=$(( limit - total ))
    result=$(man -P cat "$page" 2>/dev/null | col -b | grep -in -m "$remaining" -C 1 -- "$pattern"); mann_rc=$?
    (( mann_rc == 130 )) && return 130
    [[ -n $result ]] || continue
    print -r -- "===== $page ====="; print -r -- "$result"
    matches=$(print -r -- "$result" | grep -Ec '^[[:space:]]*[0-9]+:')
    (( total += matches, total >= limit )) && { print -u2 'mann: stopped after 100 matches; use a narrower search for more.'; return 0; }
  done
  return 0
}
rm() { # rm moves to Trash; use "command rm" for permanent deletion.
  emulate -L zsh
  local arg remaining parsing_options=1 verbose=0
  local -a files trash_options=(-s)
  for arg in "$@"; do
    if (( parsing_options )) && [[ $arg == -- ]]; then parsing_options=0
    elif (( parsing_options )) && [[ $arg == --force || $arg == --recursive || $arg == --interactive || $arg == --dir ]]; then continue
    elif (( parsing_options )) && [[ $arg == --verbose ]]; then verbose=1
    elif (( parsing_options )) && [[ $arg == --* ]]; then print -u2 "rm: unsupported option for Trash: $arg"; return 2
    elif (( parsing_options )) && [[ $arg == -?* ]]; then
      [[ $arg == *v* ]] && verbose=1
      remaining=${${arg#-}//[dfiIRrv]/}
      [[ -n $remaining ]] && { print -u2 "rm: unsupported option for Trash: $arg"; return 2; }
    else files+=("$arg")
    fi
  done
  (( ${#files} )) || { print -u2 'usage: rm [options] <path>...'; return 2; }
  (( verbose )) && trash_options+=(-v)
  /usr/bin/trash "${trash_options[@]}" "${files[@]}"
}
_auto_venv_chpwd() {
  local directory=$PWD target=
  while [[ $directory != / && ! -f $directory/.venv/bin/activate ]]; do directory=${directory:h}; done
  [[ -f $directory/.venv/bin/activate ]] && target=$directory/.venv
  if [[ -n $target && $VIRTUAL_ENV != $target ]]; then
    [[ -n ${_AUTO_VENV-} && $VIRTUAL_ENV == $_AUTO_VENV ]] && deactivate 2>/dev/null
    source "$target/bin/activate"
    typeset -g _AUTO_VENV=$target
  elif [[ -z $target && -n ${_AUTO_VENV-} ]]; then deactivate 2>/dev/null; unset _AUTO_VENV
  fi
}
add-zsh-hook chpwd _auto_venv_chpwd
tree() {
  local show_hidden=0
  [[ ${1-} == -a ]] && { show_hidden=1; shift; }
  local directory=${1:-.}
  [[ -d $directory ]] || { print -u2 "tree: not a directory: $directory"; return 1; }
  _tree_walk "$directory" '' "$show_hidden"
}
_tree_walk() {
  local directory=$1 prefix=$2 show_hidden=$3 path name branch child_prefix
  local -a items
  if (( show_hidden )); then items=("$directory"/*(DN)); else items=("$directory"/*(N)); fi
  local total=${#items} index=0
  for path in "${items[@]}"; do
    (( ++index )); name=${path:t}
    if (( index == total )); then branch='└── '; child_prefix="${prefix}    "; else branch='├── '; child_prefix="${prefix}│   "; fi
    if [[ -d $path ]]; then printf '%s%s%s/\n' "$prefix" "$branch" "$name"; [[ -L $path ]] || _tree_walk "$path" "$child_prefix" "$show_hidden"
    else printf '%s%s%s\n' "$prefix" "$branch" "$name"
    fi
  done
}
