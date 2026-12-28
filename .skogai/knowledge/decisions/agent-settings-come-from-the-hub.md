---
type: decision
status: accepted
date: 2026-12-28
deciders: [skogix]
supersedes: [claude-settings-come-from-one-base]
superseded_by: []
concerns: []
---

# Every agent's JSON settings come from the hub, local values win

`skogai claude` could only do one file, and kept hooks in a layout of its own that went stale when atuin changed its hooks. `skogai settings` does the same merge for a list of files, and replaces it.

- **`config/commands/settings/files.json` lists the files.** Now: Claude Code's `settings.json`, opencode's `opencode.json`, Cursor's `mcp.json`. Another JSON file is one line there and a folder in `config/settings/`.
- **The content is in the agent's own format**, so a tool's documented snippet can be pasted: `config/settings/<name>/base.json` for every machine, `<tool>.json` for machines where the test in `config/settings/tools.json` passes. A tool's file can hold hooks, MCP servers or any other value.
- **A value set on the machine wins**, as before. The module remembers what the hub said last time. A value that still says so follows the hub; any other is listed by `skogai settings check` and changes only with `install --force`. `skogai update` runs `install`.
- **Not in the hub**, so set per machine: `permissions` and `autoMode` (what an agent may do is decided per machine, and this repo is public), `remoteControlAtStartup` and `crossSessionInbound` (who may reach a session), `theme` of Claude Code, `skillOverrides`, and third-party plugins such as claude-mem.
- **Left out on purpose:** `~/.claude.json` (Claude Code rewrites it all the time, so a merge can lose its changes), Codex (`config.toml` is not JSON, and its hooks need the trust question in `.skogai/todo.list` answered first), and hooks in Cursor's own shape.
