---
title: Hidden editors that fill memory come from probing commands that ignore the usage flag
author: Emil
date: 2026-12-28
branch: master
cost: { minutes: 1, tokens: 8072 }
id: l-dc34ac9e
scope: repo
status: active
src: agent
---

## Decided
- The tool now stops everything a hanging command started. The two old personal commands also answer the usage flag, so the installed older version no longer triggers it either.
- Pushed without a version bump, because a bump on master is a release and Skogix approves releases separately.

## Tried and ruled out
- Blaming the Claude desktop app: its process group showed 7 GB, but most of that was leftover editors from test runs started inside it.

## Watch out
- Most of the memory is not the editor but its Copilot helper, about 200 MB each. Sort by memory plus swap; by RAM alone they are easy to miss.
- The CLI repo's commit hook refuses direct commits to master; use a branch and a pull request.
- Committing with an empty path list commits everything staged, including another session's work. Check that the file exists first.

In the code: `.skogai/src/cli/src/extspec.rs` (`capture`); the two commands are `skogai-edit` and `skogai-pager` in the personal bin folder; read `RssAnon` and `VmSwap` in `/proc/<pid>/status`.
