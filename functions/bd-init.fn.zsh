function bd {
  local args=("$@")

  if (( $#args > 0 )) && [[ "${args[1]}" == "init" ]] && [[ -n "${BEADS_INIT:-}" ]]; then
    args=(init "${(z)BEADS_INIT}" "${args[@]:1}")
  fi

  command bd "${args[@]}"
}
