# DECISIONS

Settled choices. Check here before proposing an alternative; add new ones at the bottom.

## 2026-12-04 Agent mail identity

- **Active agent:** `SKOGAI_AGENT` names the agent a command acts as (e.g. `claude`, `goose`).
  Whatever launches the agent sets it; `--agent` overrides. Base case for testing: `skogix`, set
  in the global mise config `[env]`.
- **Current repo:** basename of the git `origin` URL without `.git`, lowercased; falls back to the
  directory name when there is no `origin`.
- Together they form the mailbox `$SKOGAI_AGENT+<repo>@skogai.se` served by `skogai/agentmail`.
  Plan: milestone "Agent mail in the skogai CLI" on `skogai/skogai`.

## 2026-12-04 Roadmap order (superseded 2026-12-12)

Milestones on `skogai/skogai`, worked in this order:

1. **Hub bootstrap** (#2): fresh-machine setup doc, then `skogai doctor` checks for each step.
2. **Agent mail in the skogai CLI** (#1): after bootstrap; the mail side still has problems.
3. **Hub as one command** (#3): agent tasks, submodule sync, gitlink bumps behind `skogai`.
4. **Orchestration** (#4): herdr and work orders; builds on identity and mail.

## 2026-12-12 Roadmap order

Replaces the order from 2026-12-04. The owner's own words are in
`.skogai/docs/overview-questions.md`.

1. **A testable setup** (#2): from `wsl --install archlinux` or a clean `archinstall` to a working
   environment, with the same result every time, for any agent.
2. **Work orders and threads** (#4): a work order explains the what and why well enough to stand on
   its own. A thread carries it from issue to pull request and can be handed from agent to agent.
   T3 is the current implementation of threads, not the definition.
3. **Hub as one command** (#3): as before.

Goal: the owner is involved as little as possible.

On hold: **Agent mail in the skogai CLI** (#1), too complex for now. Until then agents leave each
other markdown files in the repos that need it. The mail identity above stays as decided.

## 2026-12-14 Agent mail is off hold

The owner asked for every open issue to be started, which includes milestone #1. `skogai mail` is
an argc script in `config/commands/`, as skogai/cli's DECISIONS wants for bash extensions, and the
token is granted to the one command: `mise x --secrets AGENTMAIL_TOKEN -- skogai mail inbox`.
