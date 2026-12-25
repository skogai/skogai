---
title: "skogai fj hands fj a stored token, because fj ignores secrets in the environment"
author: Emil
date: 2026-12-25
branch: master
cost: { minutes: 3, tokens: 95330 }
id: l-1afc0c8d
scope: repo
status: active
src: agent
touches:
  - ".skogai/src/cli"
  - ".skogai/tests/skogai-fj.test.sh"
  - config/commands/skogai-fj
  - config/commands/skogai-fj.usage.kdl
---

## Decided
`config/commands/skogai-fj` always passes `-H git.skogai.se` and, when fj's keys.json has no token for it, stores fnox's SKOGAI_GIT_TOKEN there through stdin (`login`). After a rotation: `skogai fj login`.
`config/commands/skogai-fj.usage.py` writes `skogai-fj.usage.kdl` (first level) and `skogai-fj.usage.d/<command>.kdl` (the rest) from `fj <command> -h`. Run it after an fj upgrade; `.skogai/tests/skogai-fj.test.sh` fails when they differ. Live values (repos, issues, PRs, users, tags, …) come from `skogai fj __complete`, 2 s limit, never logging in.

## Tried and ruled out
`mise exec --secrets-all -- fj whoami --host https://git.skogai.se`: it works, but the secrets do nothing. fj 0.7 reads tokens only from ~/.local/share/forgejo-cli/keys.json.
All 2,700 lines in the one sidecar: completion worked, but every TAB on any `skogai` command went from 78 to 210 ms. A `mount` below each first-level command is read only there.
`-H` as a global flag on `fj`: usage hands it to the mount as `skogai -H x fj __spec …`, which fails.

## Watch out
Without a host, fj asks the current repo's origin. On a GitHub repo `fj whoami` fails with "410 Gone".
`fj auth add-token` does not replace an existing entry, not even an empty one: log out first.
usage stops looking for subcommands at the first value, so `issue edit 1 labels --add` only completes because `after_value` repeats the subcommand's flags and values on the parent. The side effect: subcommands are offered again after `issue edit 1 title`.
A `run` completer that prints nothing makes TAB offer file names; exiting 1 offers nothing.
`skogai help fj` needs skogai 0.16.2 or later: older ones cannot render a mount inside an extension.
