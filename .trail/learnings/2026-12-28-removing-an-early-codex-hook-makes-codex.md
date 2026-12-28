---
title: Removing an early Codex hook makes later hooks need review
author: codex
date: 2026-12-28
branch: master
id: l-239a158a
scope: repo
status: active
src: agent
touches:
  - config/commands/settings/merge.jq
  - config/commands/settings/files.json
  - ".skogai/tests/codex-home.test.sh"
---

## Decided
Keep Codex hook removals report-only when considering skogai settings integration. The drop_hook function in config/commands/settings/merge.jq compacts groups within an event. Codex uses the source path, event, group index and handler index to look up trust.

## Tried and ruled out
In a disposable home with Codex CLI 0.180.0, register hooks.json in a private copy of settings/files.json. Use skogai settings install to add three distinct harmless PreToolUse commands in separate groups with the same matcher. Trust those three through native review and compare hooks/list before and after removing the first via the merger. Both surviving currentHash values stayed identical, but both keys shifted and trustStatus went from trusted to modified. Removing only the last group from the original three preserved trust for both survivors.

## Watch out
Reintroducing the missing declaration appends it via add_hook. In this experiment all three then showed modified. Restoring the original hooks.json order restored all three to trusted without changing config.toml. Never rewrite trust records to compensate. Check trustStatus separately from enabled, which stayed true throughout.
