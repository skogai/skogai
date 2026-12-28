---
type: decision
status: superseded
date: 2026-12-27
deciders: [skogix]
supersedes: []
superseded_by: [agent-settings-come-from-the-hub]
concerns: []
---

# Claude Code's settings come from one base, local values win

Claude Code and the installers of other tools all write `~/.claude/settings.json`, so it can be neither a link to a shared file nor a copy of one. The three machines had drifted: the workstation held everything, the laptop and the 1080 next to nothing.

- **`skogai claude install` merges** `config/claude/settings.json` into it, value by value; `skogai update` runs it. What the base does not name is left alone.
- **A value set on the machine wins.** The module remembers what the base said last time. A value that still says so follows the base; any other is the owner's own, is listed by `skogai claude check`, and changes only with `install --force`.
- **Hooks follow the tools.** `config/claude/hooks.json` has the hooks of each tool with a test for whether it is installed. They are added where the tool is, and removed where it is not.
- **Not in the base**, so set per machine: `permissions` and `autoMode` (what an agent may do is decided per machine, and this repo is public), `remoteControlAtStartup` and `crossSessionInbound` (who may reach a session), `theme`, `skillOverrides`, and third-party plugins such as claude-mem.
- mise keeps the history of the file per machine, as before.
