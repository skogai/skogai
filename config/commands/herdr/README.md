# herdr

Herdr App mod package (Skogix Terminals) from the `.skogai/src/herdr` submodule.

| verb | what |
|---|---|
| `skogai herdr install` | run the submodule's `mise run install` into `$HERDR_APP_HOME` (default `~/.config/herdr-app`) |
| `skogai herdr check` | run the submodule's `mise run check` (`herdr-app check` on the prefix mod) |

The installer is idempotent and refuses to overwrite different files or
conflicting keys. Try it elsewhere with `HERDR_APP_HOME="$(mktemp -d)" skogai herdr install`.
