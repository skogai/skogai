# atuin

Shell history across machines: health checks and their tests.

| verb | what |
|---|---|
| `skogai atuin health` | every check in `health.d/`: `ok|FAIL <check>[: detail]` lines, exit 1 if one failed |
| `skogai atuin test` | every test in `tests/` |

Knowledge about atuin itself (setup, gotchas) stays on the config repo's
page for it, `~/.config/skogai/shell/atuin.md`.
