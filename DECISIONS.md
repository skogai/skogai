# DECISIONS

Settled choices. Check here before proposing an alternative; add new ones at the bottom.

## 2026-12-04 Agent mail identity

- **Active agent:** `SKOGAI_AGENT` names the agent a command acts as (e.g. `claude`, `goose`).
  Whatever launches the agent sets it; `--agent` overrides. Base case for testing: `skogix`, set
  in the global mise config `[env]`.
- **Current repo:** basename of the git `origin` URL without `.git`, lowercased; falls back to the
  directory name when there is no `origin`.
- Together they form the mailbox `$SKOGAI_AGENT+<repo>@skogai.se` served by `skogai/agentmail`.
  Plan: milestone "Agent mail in the skogai CLI" on `skogai/skogai`.

## 2026-12-04 Roadmap order

Milestones on `skogai/skogai`, worked in this order:

1. **Hub bootstrap** (#2): fresh-machine setup doc, then `skogai doctor` checks for each step.
2. **Agent mail in the skogai CLI** (#1): after bootstrap; the mail side still has problems.
3. **Hub as one command** (#3): agent tasks, submodule sync, gitlink bumps behind `skogai`.
4. **Orchestration** (#4): herdr and work orders; builds on identity and mail.
