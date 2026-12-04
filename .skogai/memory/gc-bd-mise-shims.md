---
name: gc-bd-mise-shims
description: gc refuses bd reached through a mise shim; bd/dolt are pinned globally to a gc-inventoried version
metadata:
  node_type: memory
  type: project
  originSessionId: 82a4831e-00a8-49ed-acbb-9f84399591ab
  modified: 2026-11-29T23:16:16.624Z
---

Gas City's `gc bd` refuses a bd reached through a mise shim. gc finds bd with `exec.LookPath`, follows the symlink, and walks `--help` on the target. A shim is a symlink to the mise binary, so gc sees mise's command tree (`cmd/gc/bd_inventory_trust.go:96,371,520` in ~/.local/src/gascity). It only works when mise activate puts the real install dir on PATH, with bd active for that directory.

On 2026-11-30 skogix pinned these globally in ~/.config/mise/config.toml: `aqua:gastownhall/beads` = "1.3.4" and `aqua:dolthub/dolt` = "2.7.7". An earlier `mise use` in ~/.local/src/gascity had pinned them only in its untracked `.skogai/config/mise.toml`. That file still says "latest" and overrides the global pin in that directory.

**Why:** gc only accepts bd builds it has a pinned inventory for (1.3.0-enterprise, 1.3.2 and 1.3.4 in the gc build of 2026-11-30). A `latest` pin breaks gc on the next beads release, and a shim breaks it every time.

**How to apply:** if `gc bd` says "bd has no pinned gc bd inventory", check that `command -v bd` resolves to an `installs/` path at an inventoried version, not to `shims/`. Bump the global pin only to a version gc has an inventory for.
