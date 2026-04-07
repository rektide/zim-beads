(( ${+commands[bd]} )) || return

local _zim_beads_dir=${0:h}

# sourcing functions
() {
  local fn
  for fn in "$1"/functions/*.fn.zsh(N); do
    source "$fn"
  done
} "$_zim_beads_dir"

# generating completions
() {
  local command=${commands[bd]}
  local compfile=$1/functions/_bd
  if [[ ! -e $compfile || $compfile -ot $command ]]; then
    $command completion zsh >| $compfile
    print -u2 -PR "* Detected a new version of 'bd'. Regenerated completions."
  fi
} "$_zim_beads_dir"
