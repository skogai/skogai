---
type: decision
status: accepted
date: 2026-12-04
deciders: [skogix]
supersedes: []
superseded_by: []
concerns: []
---

# Agent mail identity

- **Active agent:** `SKOGAI_AGENT` names the agent a command acts as (e.g. `claude`, `goose`).
  Whatever launches the agent sets it; `--agent` overrides. Base case for testing: `skogix`, set
  in the global mise config `[env]`.
- **Current repo:** basename of the git `origin` URL without `.git`, lowercased; falls back to the
  directory name when there is no `origin`.
- Together they form the mailbox `$SKOGAI_AGENT+<repo>@skogai.se` served by `skogai/agentmail`.
  Plan: milestone "Agent mail in the skogai CLI" on `skogai/skogai`.
