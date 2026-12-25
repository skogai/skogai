---
title: "Commands with options become argc scripts, and argc validates the names"
author: Emil
date: 2026-12-25
branch: worktree-decisions-argc
cost: { minutes: 1, tokens: 2213 }
id: l-41c43bd5
scope: repo
status: active
replaces: l-07020935
src: agent
touches:
  - ".skogai/tests/skogai-decisions.test.sh"
---

## Decided
Port the decisions command by swapping only parsing and dispatch for argc tags and keeping the record logic. Settings load inside each command, so help stays fast. Skogix chose record names as plain validated choices: the function lists the file names without their ending, and argc rejects anything else and shows the valid names. The command needs no existence checks of its own.

## Tried and ruled out
Suggest-only names, with titles as descriptions and a hand-written "no decision" error. It let wrong names through and was more code. Names typed with `.md` are rejected on purpose.

## Watch out
- argc prints help and exits 0 when no command is given; skogai's contract wants 2.
- argc 1.25 does not apply a flag's environment binding, so the JSON variable is read by hand.
- Making a new argc module writes into the live hub by default, even from another repo or a worktree.
- One test of the decisions command fails in a linked worktree with the original script too, because the installed CLI resolves the live hub's config.

In the code: `config/commands/skogai-decisions`, `_choice_decision` used as [`fn`] rather than [?`fn`], `skogai module new --argc --dir <dir>`, `.skogai/tests/skogai-decisions.test.sh` ("skogai: base found from config layer").
