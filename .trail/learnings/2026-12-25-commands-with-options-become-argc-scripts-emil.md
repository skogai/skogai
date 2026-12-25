---
title: Commands with options become argc scripts; the decisions command is the worked example
author: Emil
date: 2026-12-25
branch: worktree-decisions-argc
cost: { minutes: 5, tokens: 130011 }
id: l-07020935
scope: repo
status: active
src: agent
touches:
  - config/commands/skogai-decisions
  - config/commands/skogai-decisions.usage.kdl
  - config/decisions/README.md
  - ".skogai/tests/skogai-decisions.test.sh"
---

## Decided
Port the decisions command by swapping only parsing and dispatch for argc tags and keeping the record logic as it was, so old and new output can be compared directly. Settings load inside each command, not at the top level, so help and rejected command lines stay fast. This is proposed in a draft PR; the owner has not merged it yet.

## Tried and ruled out
Validating record names strictly through computed choices: it would reject names given with `.md`, which the command accepts. Names and concerns are suggested only; statuses are validated.

## Watch out
- argc prints help and exits 0 when no command is given; skogai's contract wants 2.
- argc 1.25 does not apply a flag's environment binding, so the JSON variable is read by hand.
- Making a new argc module writes into the live hub by default, even from another repo or a worktree.
- One test of the decisions command fails in a linked worktree with the original script too, because the installed CLI resolves the live hub's config.

In the code: `config/commands/skogai-decisions`, `_choice_*` functions with `[?`, `skogai module new --argc --dir <dir>`, `.skogai/tests/skogai-decisions.test.sh` ("skogai: base found from config layer").
