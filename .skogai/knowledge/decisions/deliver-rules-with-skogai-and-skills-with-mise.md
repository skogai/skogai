---
type: decision
status: accepted
date: 2026-12-27
deciders: [skogix]
supersedes: []
superseded_by: []
concerns: []
---

# Rules come from the hub, skills from mise

Skillshare did both and was removed on 2026-12-27; its work moves into the skogai CLI.

- **Rules** are files in `config/rules/`. `skogai rules install` gives them to every agent on the machine: a link per rule for Claude Code, a marked block in the global instruction file for the others (`config/commands/rules/agents.json`). `skogai update` runs it, so an edit here reaches every machine.
- **Skills** stay with `mise skills sync`, which already links the skills of the installed tool versions and takes others from GitHub or a path through `[skills]`. `skogai` does not get a second mechanism for them.
- Ten of skillshare's thirteen rules came along, brought up to date. Left out: `argc-conventions` and `runner-conventions`, which later decisions contradict, and `herdr-orchestration`, which requires work orders in a folder that no longer exists. They are in `skogai/skillshare`, `extras/rules/`.
- A rule reaches every agent in every project, so it is short, and one that only matters for some files says so with `paths`.
