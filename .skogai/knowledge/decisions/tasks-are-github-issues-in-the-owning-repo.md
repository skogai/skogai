---
type: decision
status: accepted
date: 2026-12-30
deciders: [skogix]
supersedes: []
superseded_by: []
concerns: []
---

# Tasks are GitHub issues in the repo that owns the work

## Context

The hub is to be the place where every project is managed and tasks are given to agents, who report back. The roadmap decision `roadmap-testable-setup-first` asks for work orders that stand on their own and threads that can be handed from agent to agent. Tasks could live in the owning repo, all in the hub, or on Forgejo.

## Decision

Skogix chose GitHub, in the repo that owns the work. The hub is public, so one list there would leave private projects without a place, and most repos on Forgejo are mirrors of GitHub.

Claude chose the rest of the first version, open to change:

- The issue is the lasting record of a task. T3 or `hc` is where the conversation runs.
- Its label and assignee are its state, and `ready-for-agent` is the approval to start.
- Projects are files in `config/projects/`, private ones in `~/.config/skogai/projects/`.
- `skogai project` and `skogai task` are the interface. All issue calls are in `skogai-task`.

## Consequences

- Any agent can take over a task by reading its issue, also after a reboot.
- A task in a public repo is public: no secrets and no private names in it.
- Not built yet: work that spans repos, starting tasks by themselves, agents in the cloud, and a view in the dashboard.
