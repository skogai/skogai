---
title: "Restart closed named agents every five minutes, and on update only where the restart timer is on"
author: Emil
date: 2026-12-28
branch: master
cost: { minutes: 10, tokens: 162695 }
id: l-fb9df482
scope: repo
status: active
src: agent
touches:
  - config/commands/herdr/units/skogai-herdr-up.timer
  - config/commands/herdr/orchestrator.md
  - config/rules/infrastructure-repos.md
  - ".skogai/docs/hc.md"
---

## Decided
- The restart job repeats every 5 minutes, not only after login. On 2026-12-28 the orchestrator closed at 10:55 local, 17 hours after the only run, and messages waited until someone restarted it.
- `skogai update` also starts missing agents, but only where the restart timer is enabled. Steer runs on one machine; others must not get their own orchestrator.
- An agent that will not start is a warning there, because update stops at the first module that fails.
- The orchestrator starts a temporary worker in the repo that owns the work, checks its result, closes it and answers on the card.
- The existing infrastructure rule says which repo owns what, so there is no second list to maintain.
- Other machines get no orchestrator of their own; the one on the Steer machine starts workers on them when Skogix names the machine.
- The config submodule comes from the skogai2 organisation. The same name under skogai redirects to an old backup with a different history.

## Tried and ruled out
- Relying on Steer's own "agent stopped" alert: it only looks at terminals that still exist, so a terminal that is gone raises nothing. Seen by running its check against the live state.
- Renaming the replacement terminal: no hc command for it was found.
- A standing agent per repo: argued against, not tried. The repos' own instructions do the specializing, and idle agents cost memory.
- Checking the launch output to see whether the task arrived: the field was missing although both tasks had arrived. Read the worker's screen instead.
- Fetching again on the stuck machine: it succeeds and reports nothing, because it reads the old backup. The recorded commit just stays missing.

## Watch out
- A tab label is not a terminal name. A tab can say skogai-orchestrator while its terminal has no name, and Steer then delivers nothing.
- Closing a named agent on purpose needs the timer stopped first.

In the code: `config/commands/skogai-herdr` (`install`, `up`), `config/commands/herdr/units/skogai-herdr-up.timer`; Steer's check is `standing_roles_down` in `~/.local/src/steer/system_status.py`.
- A running orchestrator keeps the instructions it started with; send it the changed file or restart it.

In the code: `config/commands/herdr/orchestrator.md`, `config/rules/infrastructure-repos.md`; the missing field is `first_message.sent`, which `.skogai/docs/hc.md` describes.
- Pulling the hub does not change the address a machine already uses, and `skogai update` leaves checked-out submodules alone. Sync the address, then update the submodule.
- Doctor only says the submodule is not at the recorded commit; it does not say that commit cannot be fetched.
- To check an address, fetch the recorded commit from it into an empty repo. A machine that already has the commit hides the problem.

In the code: `.gitmodules`, `.skogai/src/cli/src/cli/update.rs` (`InitSubmodules`); `git submodule sync -- .skogai/src/config && git submodule update --init -- .skogai/src/config`.
