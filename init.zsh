# framing by-way-of zim-mise, passing in directory holding the script
(( ${+commands[bd]} )) && () {
  local command=${commands[bd]}

    # generating completions
  local compfile=$1/functions/_bd
  if [[ ! -e $compfile || $compfile -ot $command ]]; then
    $command completion zsh >| $compfile
    print -u2 -PR "* Detected a new version 'bd'. Regenerated completions."
  fi
} ${0:h}  
