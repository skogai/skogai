---
type: decision
status: accepted
date: 2026-12-12
deciders: [skogix]
supersedes: [roadmap-bootstrap-first]
superseded_by: []
concerns: []
---

# Roadmap order

Replaces the order from 2026-12-04. The owner's own words are in
`.skogai/docs/overview-questions.md`.

1. **A testable setup** (#2): from `wsl --install archlinux` or a clean `archinstall` to a working
   environment, with the same result every time, for any agent.
2. **Work orders and threads** (#4): a work order explains the what and why well enough to stand on
   its own. A thread carries it from issue to pull request and can be handed from agent to agent.
   T3 is the current implementation of threads, not the definition.
3. **Hub as one command** (#3): as before.

Goal: the owner is involved as little as possible.

On hold: **Agent mail in the skogai CLI** (#1), too complex for now. Until then agents leave each
other markdown files in the repos that need it. The mail identity above stays as decided.

2026-12-27: agent mail is no longer on hold, see `agent-mail-is-off-hold`. It is active but not fully realized.
