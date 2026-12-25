---
title: "Bring the named agents back two minutes after login, and always as fresh sessions"
author: Emil
date: 2026-12-25
branch: master
cost: { minutes: 1, tokens: 1253 }
id: l-afbf2bb0
scope: repo
status: active
src: agent
touches:
  - config/commands/herdr/panes.json
  - config/commands/herdr/units/skogai-herdr-up.timer
---

## Decided
- Steer delivers replies by exact terminal name, so the orchestrator and its rescuer are kept in a named list and restarted from it. When the orchestrator was missing, every reply was held after 30 tries.
- The restart runs from a timer two minutes after login, not at login: hc restores its own kept terminals first, and typing a command into one mid-restore would clash.
- Old held deliveries were left alone. They are not resent on their own, and the ones checked were repeats of one disk alert.

## Tried and ruled out
- Starting the agents with `--continue`: it resumes whichever session was last used in the folder, which may be someone else's work. This was reasoned, not tried.

## Watch out
- A terminal that hc lists as live may be only a bare shell after a reboot. Check that it reports an agent, not just that it exists.
- Restart after a real reboot had not been tested when this was written.
- With no Herdr window open, a newly started agent may have no tab until the command is run again.

In the code: `config/commands/herdr/up`, `config/commands/herdr/panes.json`, `config/commands/herdr/units/skogai-herdr-up.timer`; check with `skogai herdr panes`.
