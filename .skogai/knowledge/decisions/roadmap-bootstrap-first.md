---
type: decision
status: superseded
date: 2026-12-04
deciders: [skogix]
supersedes: []
superseded_by: [roadmap-testable-setup-first]
concerns: []
---

# Roadmap order

Milestones on `skogai/skogai`, worked in this order:

1. **Hub bootstrap** (#2): fresh-machine setup doc, then `skogai doctor` checks for each step.
2. **Agent mail in the skogai CLI** (#1): after bootstrap; the mail side still has problems.
3. **Hub as one command** (#3): agent tasks, submodule sync, gitlink bumps behind `skogai`.
4. **Orchestration** (#4): herdr and work orders; builds on identity and mail.
