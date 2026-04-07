# zim-beads

> [Zimfw](https://zimfw.sh/) module for [beads](https://github.com/anomalyco/beads) completions and init defaults.

## BEADS_INIT

Set `BEADS_INIT` to pass default flags to `bd init`:

```sh
export BEADS_INIT="--skip-agents"
```

Now `bd init` automatically runs as `bd init --skip-agents`.
