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
---

## Decided
`config/commands/skogai-fj` always passes `-H git.skogai.se` and, when fj's keys.json has no token for it, stores fnox's SKOGAI_GIT_TOKEN there through stdin (`login`). After a rotation: `skogai fj login`.

## Tried and ruled out
`mise exec --secrets-all -- fj whoami --host https://git.skogai.se`: it works, but the secrets do nothing. fj 0.7 reads tokens only from ~/.local/share/forgejo-cli/keys.json.

## Watch out
Without a host, fj asks the current repo's origin. On a GitHub repo `fj whoami` fails with "410 Gone".
`fj auth add-token` does not replace an existing entry, not even an empty one: log out first.
