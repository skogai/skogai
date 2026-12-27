---
title: Gaming mode turns things off and leaves bringing them back to a reboot
author: Emil
date: 2026-12-27
branch: cli-0.17
cost: { minutes: 4, tokens: 32927 }
id: l-836d6ea4
scope: repo
status: active
src: agent
touches:
  - ".skogai/tests/skogai-gaming.test.sh"
  - config/commands/skogai-gaming
  - config/commands/gaming/apps.list
  - config/commands/gaming/keep.list
  - config/commands/skogai-gaming.usage.kdl
  - ".skogai/src/cli"
  - ".skogai/knowledge/decisions/claude-settings-come-from-one-base.md"
  - ".skogai/tests/skogai-claude.test.sh"
  - AGENTS.md
  - config/claude/hooks.json
---

## Decided
- Gaming mode only stops things; there is no "off" command. A reboot restores everything (quadlet services start on boot, apps when opened), so it saves no state.
- The skognet services stay running so remote access (tailscale, cloudflare, pangolin) works during a game.

## Watch out
- The commit hook's shellharden quotes a bare `$var`, so a word-split list of unit names turns into one argument with newlines in it. Pass lists through an array (mapfile). The test stops two units so it catches this.

In the code: config/commands/skogai-gaming, config/commands/gaming/{apps,keep}.list, .skogai/tests/skogai-gaming.test.sh
