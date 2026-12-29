---
type: decision
status: proposed
date: 2026-12-29
deciders: [claude]
supersedes: []
superseded_by: []
concerns: []
---

# The fleet crew sleeps in named panes

Skogix asked for pre-named, managed Herdr panes for the whole crew; Claude chose how, so this stays proposed until Skogix confirms it.

- **`skogai herdr` manages them**, in the same `panes.json` as the orchestrators, in a space of their own called `fleet`.
- **They start asleep.** 17 running agents do not fit in 16 GB next to the rest. A sleeping pane is a prompt that holds the name and becomes the agent on Enter or on `hc send <name> "<task>"`.
- **They are off until asked for** (Skogix, 2026-12-29): `skogai herdr crew on` or `up NAME`. The timer and `skogai update` never open them; 17 standing tabs were noise, and a fault in waking them started all 17 agents at once.
- **The pane outlives the agent.** When the agent ends or fails to start, the pane is asleep again and the error stays readable.
- **`hc send` is the one way to reach a crew member**, asleep or awake. `hc run` with the name is refused.
