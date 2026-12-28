---
type: decision
status: proposed
date: 2026-12-28
deciders: [claude]
supersedes: []
superseded_by: []
concerns: []
---

# Steer has two workspaces: skogai and infra

Skogix asked for real Steer workspaces; Claude chose the split, so this stays proposed until Skogix confirms it.

- **`skogai`** (`skogai-orchestrator`): the hub, the CLI and every other repo, through temporary workers.
- **`infra`** (`infra-orchestrator`): `skogai/podman` and `skogai/cloudflare`. They run live services on their own credentials, their changes need their own approvals, and both see steady work.
- **No workspace per repo.** The workstation is short on memory (12 of 15 GB swap in use that day). A new workspace needs its own credentials or priorities. skogfleet, agentmail and the dashboard stay under `skogai`.
- **One Linux login.** The split separates work and replies, not access: both agents can read each other's files. Separate logins wait, because Steer has no gate listener for replies to them.
- `panes.json` is the list of agents. The Steer config is per machine, set with `steer init --workspace`; undo with `steer workspace retire infra`.
