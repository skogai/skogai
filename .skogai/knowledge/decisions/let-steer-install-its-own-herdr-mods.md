---
type: decision
status: proposed
date: 2026-12-28
deciders: [claude]
supersedes: []
superseded_by: []
concerns: []
---

# Steer installs its own Herdr mods; our package only adds the way in

Skogix asked to combine Steer's Herdr package with `skogai herdr`; Claude chose how, so this stays proposed until Skogix confirms it.

- **Steer's files stay Steer's.** `skogai herdr install`, and so `skogai update`, runs `steer init --herdr-mods` where Steer is installed. Copying about 1 MB of mods into `skogai/herdr` would go stale: the mods must match the Steer version, and `steer doctor` checks that.
- **`skogai/herdr` adds the way in:** `ctrl-space` then `s`, `d` or `S`, and the keys of the `steer` layout. The entries are hidden without Steer.
- **Steer's `global` keys are left out.** `ctrl-shift-s` (scrollback) and `ctrl-shift-y` (herdr-customize) are in use.
- **The `skogix` layout is unchanged.** Steer floats over any layout, or takes the whole window as its own layout.
