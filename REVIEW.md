# zim-beads Review

## Summary

Minimal zimfw plugin that auto-generates zsh completions for the `bd` (beads) CLI. Functional but has some robustness concerns.

**Effort to address: S (<1h)**

## Strengths

- Lazy regeneration via `-ot` timestamp check
- Self-contained anonymous function with `${0:h}` resolution
- Guard clause `${+commands[bd]}` prevents errors when bd missing
- Follows zim-mise patterns

## Issues

| Severity | Issue | Recommendation |
|----------|-------|----------------|
| Medium | Writes to module's `functions/` dir—modifies plugin checkout, fails if read-only | Use cache dir: `${XDG_CACHE_HOME:-$HOME/.cache}/zim/beads/_bd` |
| Medium | Timestamp check unreliable with mise/asdf shims (mtime doesn't reflect version changes) | Optionally check `bd --version` and embed in completion header |
| Medium | Truncated/empty `_bd` if generation fails mid-stream | Write to temp file, `mv` on success |
| Low | Variable named `command` shadows builtin | Use `bd_cmd` |
| Low | No `emulate -L zsh` for option isolation | Add at start of anonymous function |
| Low | No `compdef` fallback if `compinit` already ran | Explicitly register after generation |

## Suggested Revision

```zsh
(( $+commands[bd] )) && () {
  emulate -L zsh
  setopt local_options no_aliases

  local bd_cmd=${commands[bd]}

  # Use a writable cache dir, not the module checkout
  local cache_dir=${XDG_CACHE_HOME:-$HOME/.cache}/zim/beads
  local compfile=$cache_dir/_bd

  mkdir -p $cache_dir
  fpath=($cache_dir $fpath)

  # Version-based staleness (more robust than mtime with shims)
  local bd_ver; bd_ver=$($bd_cmd --version 2>/dev/null) || bd_ver=""
  local needs_regen=0

  if [[ ! -e $compfile ]]; then
    needs_regen=1
  elif [[ -n $bd_ver ]] && ! grep -Fq "bd-version: $bd_ver" $compfile 2>/dev/null; then
    needs_regen=1
  elif [[ $compfile -ot $bd_cmd ]]; then
    needs_regen=1
  fi

  if (( needs_regen )); then
    local tmp=${compfile}.tmp.$$
    if $bd_cmd completion zsh >| $tmp; then
      [[ -n $bd_ver ]] && print -r -- "# bd-version: $bd_ver" >> $tmp
      mv -f -- $tmp $compfile
      print -u2 -PR "* Regenerated bd completions."
    else
      rm -f -- $tmp
    fi
  fi

  # If compinit already ran, ensure it's registered
  autoload -Uz _bd 2>/dev/null
  (( $+functions[compdef] )) && compdef _bd bd 2>/dev/null
} ${0:h}
```

## Trade-offs

- **Cache dir vs module dir**: Avoids mutating plugin checkout, survives updates, no permission issues
- **Version stamp**: Handles shim-based installs where mtime isn't informative
- **Temp file write**: Prevents broken `_bd` if generation fails

## When to Consider More Complexity

- Users frequently change `bd` versions
- Shim-related false negatives become common
- Startup performance becomes a concern (consider async/precmd hooks)
