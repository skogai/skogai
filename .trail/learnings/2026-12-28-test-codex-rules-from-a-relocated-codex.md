---
title: Test Codex rules from a relocated hub and a clean home
author: codex
date: 2026-12-28
branch: master
cost: { minutes: 2, tokens: 45476 }
id: l-67d3f86a
scope: repo
status: active
src: agent
touches:
  - config/commands/skogai-rules
  - config/rules/infrastructure-repos.md
---

## Decided
Use a temporary hub inside the fixture home when testing skogai rules for Codex. Compare the rendered instructions with that home so references to other users remain visible.

## Tried and ruled out
A fresh HOME alone also flags the path that skogai-rules generates for scoped rules because SKOGAI_CONFIG_DIR still points to the original checkout. Relocating the rules and command separates that valid pointer from the fixed paths in infrastructure-repos.md.

## Watch out
A passing skogai rules check --strict means the delivered block matches its source. Use bash .skogai/tests/codex-home.test.sh --strict to check for user-specific paths as well. The fixture supplies launcher values explicitly and cannot verify an actual Codex turn.
