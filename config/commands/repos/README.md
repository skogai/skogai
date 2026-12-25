# repos

Git repositories mise declares for this machine: Omarchy bar plugins, themes, configs and the hub.

| verb | what |
|---|---|
| `skogai repos install` | clone the declared repositories that are missing; `--dry-run` shows them |
| `skogai repos check` | is every declared repository there; exits 1 if not |

`skogai update` runs `install`. It only adds: a checkout that exists is never
pulled or changed, one with local changes is skipped.

The list is `[bootstrap.repos]` in `~/.config/mise`: `config.omarchy.toml` for
every Omarchy machine, `config.<env>.toml` for one environment. A cloned plugin
is not switched on; that is `~/.config/omarchy/shell.json`, one per machine.
