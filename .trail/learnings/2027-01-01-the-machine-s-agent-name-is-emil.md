---
title: "The machine's agent name is only a default, so Claude keeps its own name"
author: Emil
date: 2027-01-01
branch: master
cost: { minutes: 5, tokens: 72955 }
id: l-1004d25a
scope: repo
status: active
src: agent
touches:
  - ".skogai/docs/setup.md"
  - config/settings/claude/base.json
  - fnox.toml
---

## Decided
Skogix chose that Claude Code sets its own agent name at start, so agent mail opens Claude's mailbox. The machine's name (skogix) applies only when nothing set a name before.

## Tried and ruled out
Setting the name only in Claude's settings. mise applies its environment again in every command, so a plain value there replaced the name Claude started with.

## Watch out
Each machine has its own mise file. Only the workstation was changed on 2027-01-01; the laptop and the 1080 still set a plain value.

In the code: `SKOGAI_AGENT = { default = "skogix" }` in `~/.config/mise/config.workstation.toml`, and `env.SKOGAI_AGENT` in `config/settings/claude/base.json`. Check with `mise x -- printenv SKOGAI_AGENT` inside a Claude session.
