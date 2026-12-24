# Powerlevel10k segment: date of the last commit in the current git repo.
# Sourced from ~/.zshrc after ~/.p10k.zsh.
#
# Toggle:   lastcommit          (toggle)
#           lastcommit on|off
#           lastcommit status
# Format:   export P10K_GIT_LAST_COMMIT_FORMAT=relative   # 3d, 5h, 12m (default)
#           export P10K_GIT_LAST_COMMIT_FORMAT=date       # 2026-12-21
#           export P10K_GIT_LAST_COMMIT_FORMAT=both       # 3d · 2026-12-21

zmodload -F zsh/stat b:zstat 2>/dev/null
zmodload zsh/datetime 2>/dev/null

typeset -g _GLC_OFF_FILE=${XDG_CACHE_HOME:-$HOME/.cache}/p10k-git-last-commit.off
typeset -gi _GLC_ENABLED=1
[[ -e $_GLC_OFF_FILE ]] && _GLC_ENABLED=0
typeset -gA _glc_cache   # "<gitdir>:<mtime>" -> commit timestamp

function _glc_git_dir() {
  local d=$PWD
  while true; do
    if [[ -d $d/.git ]]; then REPLY=$d/.git; return 0; fi
    if [[ -f $d/.git ]]; then REPLY=; return 0; fi   # worktree/submodule: no cache key
    [[ $d == / || -z $d ]] && return 1
    d=${d:h}
  done
}

function _glc_commit_ts() {
  _glc_git_dir || return 1
  local gd=$REPLY key ts
  if [[ -n $gd ]]; then
    local -a st
    local f=$gd/logs/HEAD
    [[ -e $f ]] || f=$gd/HEAD
    zstat -A st +mtime -- $f 2>/dev/null && key="$gd:$st[1]"
  fi
  if [[ -n $key && -n ${_glc_cache[$key]} ]]; then
    REPLY=${_glc_cache[$key]}
    return 0
  fi
  ts=$(command git log -1 --format=%ct 2>/dev/null) || return 1
  [[ -n $ts ]] || return 1
  [[ -n $key ]] && _glc_cache[$key]=$ts
  REPLY=$ts
}

function prompt_git_last_commit() {
  (( _GLC_ENABLED )) || return
  _glc_commit_ts || return
  local -i ts=$REPLY diff=$(( EPOCHSECONDS - REPLY ))
  local rel date text
  if   (( diff < 3600 ));      then rel="$(( diff / 60 ))m"
  elif (( diff < 86400 ));     then rel="$(( diff / 3600 ))h"
  elif (( diff < 86400*365 )); then rel="$(( diff / 86400 ))d"
  else                              rel="$(( diff / (86400*365) ))y"
  fi
  strftime -s date '%Y-%m-%d' $ts
  case ${P10K_GIT_LAST_COMMIT_FORMAT:-relative} in
    date) text=$date ;;
    both) text="$rel · $date" ;;
    *)    text=$rel ;;
  esac
  p10k segment -i $'\uf017' -t "$text"
}

function lastcommit() {
  case ${1:-toggle} in
    on)     _GLC_ENABLED=1; command rm -f -- $_GLC_OFF_FILE ;;
    off)    _GLC_ENABLED=0; command mkdir -p -- ${_GLC_OFF_FILE:h}; : >| $_GLC_OFF_FILE ;;
    toggle) if (( _GLC_ENABLED )); then lastcommit off; else lastcommit on; fi; return ;;
    status) ;;
    *)      print -u2 "usage: lastcommit [on|off|toggle|status]"; return 1 ;;
  esac
  (( _GLC_ENABLED )) && print "last-commit segment: on" || print "last-commit segment: off"
}

# Catppuccin Mocha lavender
typeset -g POWERLEVEL9K_GIT_LAST_COMMIT_BACKGROUND='#b4befe'
typeset -g POWERLEVEL9K_GIT_LAST_COMMIT_FOREGROUND='#1e1e2e'

# Insert segment right after vcs in the left prompt (once).
if (( ! ${POWERLEVEL9K_LEFT_PROMPT_ELEMENTS[(Ie)git_last_commit]} )); then
  () {
    local -i i=${POWERLEVEL9K_LEFT_PROMPT_ELEMENTS[(ie)vcs]}
    if (( i <= $#POWERLEVEL9K_LEFT_PROMPT_ELEMENTS )); then
      POWERLEVEL9K_LEFT_PROMPT_ELEMENTS[i]=(vcs git_last_commit)
    else
      POWERLEVEL9K_LEFT_PROMPT_ELEMENTS+=(git_last_commit)
    fi
  }
fi
