# Loaded by every zsh, including non-interactive shells. Keep this silent and
# minimal so scripts and scp do not receive unexpected output.
typeset -U path PATH
path=(
  /usr/local/bin
  /Library/Frameworks/Python.framework/Versions/Current/bin
  "${path[@]}"
)
export PATH
export HOMEBREW_PREFIX=/opt/homebrew HOMEBREW_CELLAR=/opt/homebrew/Cellar HOMEBREW_REPOSITORY=/opt/homebrew
path+=(/opt/homebrew/bin /opt/homebrew/sbin)
[[ " ${LESS-} " == *" -I "* ]] || export LESS="${LESS:+$LESS }-I"
. "$HOME/.cargo/env"
