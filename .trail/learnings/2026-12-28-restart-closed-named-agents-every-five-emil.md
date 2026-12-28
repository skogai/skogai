---
title: "Restart closed named agents every five minutes, and on update only where the restart timer is on"
author: Emil
date: 2026-12-28
branch: master
cost: { minutes: 8, tokens: 158716 }
id: l-fb9df482
scope: repo
status: active
src: agent
touches:
  - config/commands/herdr/units/skogai-herdr-up.timer
---

## Decided
- The restart job repeats every 5 minutes, not only after login. On 2026-12-28 the orchestrator closed at 10:55 local, 17 hours after the only run, and messages waited until someone restarted it.
- `skogai update` also starts missing agents, but only where the restart timer is enabled. Steer runs on one machine; others must not get their own orchestrator.
- An agent that will not start is a warning there, because update stops at the first module that fails.

## Tried and ruled out
- Relying on Steer's own "agent stopped" alert: it only looks at terminals that still exist, so a terminal that is gone raises nothing. Seen by running its check against the live state.
- Renaming the replacement terminal: no hc command for it was found.

## Watch out
- A tab label is not a terminal name. A tab can say skogai-orchestrator while its terminal has no name, and Steer then delivers nothing.
- Closing a named agent on purpose needs the timer stopped first.

In the code: `config/commands/skogai-herdr` (`install`, `up`), `config/commands/herdr/units/skogai-herdr-up.timer`; Steer's check is `standing_roles_down` in `~/.local/src/steer/system_status.py`.
