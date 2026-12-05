---
name: "ways-of-working"
description: "How Skogix wants work run in this project, plus the tooling stack — read before starting a task"
---

## Working pattern

- Skogix defines scope and philosophy first, then executes incrementally with verification at each step.
- Work one task at a time.
- Ask clarifying questions during planning; mid-execution option dumps are not wanted.
- Verify each config step with a concrete shell command before moving on.
- Single-line shell commands only.
- When a command has been requested, run it rather than over-explaining.
- Notion serves as the living reference and handover document for ongoing projects — course material, preferences, and context all land there.

## Tools & resources

- Infrastructure: pfSense, Pangolin, Zitadel, Proxmox, Docker (Swarm under evaluation).
- Cloudflare: D1 (full SQL access via MCP), KV (namespace-level only), R2 (bucket-level only).
- SkogAI tooling: `skogcli`, `skogparse` (with `--raw`/`--execute` flags), `skogai` array notation, `[@name:arg]` intent syntax, per-session Unix user environments.
- Workstation: Arch Linux, i3wm, X11, zsh, kitty, tmux, starship, `zsh-autosuggestions`, `zsh-syntax-highlighting` (via pacman).
- Scripting: Python via `uv`; JS/TS avoided.
- Notion: MCP integration for page creation/update/fetch.
- GitHub MCP used for repo access; private repos require explicit confirmation of accessibility.
- Cloudflare MCP: D1 via `d1_database_query` (account ID `ae931e241550e8326149eeda10ada60d`).
