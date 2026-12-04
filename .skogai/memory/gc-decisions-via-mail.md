---
name: gc-decisions-via-mail
description: "Mayor doesn't ask the owner about PR design choices; crews pick a default and flag it as a PR comment"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 82a4831e-00a8-49ed-acbb-9f84399591ab
  modified: 2026-11-30T00:48:50.407Z
---

As Gas City mayor, don't ask the owner about PR-level design choices, whether by dialog or by mail. The crew implements the sensible default and leaves a PR comment stating the choice and the alternative, and the owner settles it in review. Use `gc mail send human` only for a decision that blocks work and has no PR to live on, and never use a blocking dialog for something that can wait.

**Why:** On 2026-11-30 skogix first answered a question dialog with "we have the mail functionality for a reason". Then, after decision mails about trail-hub PR #3 and #4, he said: "im not really understanding what you mean or are trying to do by asking me instead of commenting on the PR's themselves?" On the token question he said the answer was obvious: cover every form, the way `mise env` covers every shell.

**How to apply:** Put a line in every PR brief saying to implement the default and leave a PR comment on judgment calls. Keep the crews moving and delegate setup work too. Related: [[gc-bd-mise-shims]].
