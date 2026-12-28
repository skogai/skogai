---
title: Fleet dashboard follows the captain by name and never saves live data
author: Emil
date: 2026-12-28
branch: master
cost: { minutes: 26, tokens: 341585 }
id: l-9bb88723
scope: repo
status: active
src: agent
touches:
  - ".skogai/memory/MEMORY.md"
  - ".skogai/docs/hc.md"
  - ".skogai/src/skogfleet"
  - ".skogai/memory/.memory.lock"
  - ".skogai/src/cli"
---

## Decided
- The captain is the skogai-orchestrator terminal and the crew are the terminals below it. Both are matched by name, because a relaunched terminal gets a new address.
- hc gives status; the skogai-events log gives tool events and turns. Log rows carry the terminal address so the two can be joined.
- Live data is shown on top of the saved fleet and never saved. A signed-in fleet is stored in a cloud database, and the live part holds prompts and replies.
- The page gets descriptions of commands, never the commands or their output, since those can hold secrets.
- The crew profiles are the source. A script joins each one with a shared task contract and writes a launch template; nobody edits the templates.
- The template description starts with the terminal name to use, because the dashboard finds a crew member by that name.
- A template the script did not write is never replaced. One seat had pointed at an unrelated reviewer template.
- Kronsch has no profile, so he gets no template until Skogix writes one.
- The dashboard link opens Claude Code with the hc launch command filled in, instead of opening the crew member directly. A session opened straight from a link runs outside hc, so the dashboard would never see it.
- Launch commands name the captain as parent, so a crew member started from anywhere shows up as live.
- All seats use one folder, because subfolders that do not exist make the launch fail.

## Tried and ruled out
- Putting the terminal name in the log rows: hc exports only the address to a program.
- Quoting the description as YAML: hc prints the quotes and escapes as they stand.
- Testing with a separate config folder: the hc server reads only its own one.
- Opening the link through xdg-open on Hyprland: it reads the quotes around the program path as part of the name, finds nothing and starts a browser. An unquoted copy of the handler opened Claude correctly.

## Watch out
- A live terminal with no status is a bare shell, not an idle agent. After a reboot the orchestrator can sit at an SSH key passphrase prompt while hc still lists it as live.
- Codex sessions write no skogai-events rows, so they have status but no journal.
- The machine's global git hook refuses commits to master in the CLI repo and refuses unknown commit identities. Work there goes through a branch and a PR, and test repos must ignore the global git config.

In the code: `terminal` in `src/cli/events/hook.rs` (skogai/cli 0.19.0, from `HC_TERMINAL_ID`); `src/live/` in skogai2/skogfleet; `~/.config/git/allowed-repos.conf`.
- A runtime that has not trusted the folder stops at a dialog and the task is not sent. Launch in a folder already trusted.
- With new hooks to review, codex shows a menu, the task is typed into it and hc still reports it as sent. Read the screen.
- pi exited at start on this machine on 2026-12-28: two extensions both register web search and web fetch. The three pi seats were never seen working.

In the code: `.skogai/docs/hc.md`; `.skogai/src/skogfleet/scripts/crew-templates.ts`, `.skogai/src/skogfleet/crew/.CONTRACT.md`; `npm run crew:install` there.
- Not known: whether Claude Code rewrites its handler file and puts the quotes back.
- Pressing enter on the filled-in prompt was never tested.
- Before moving a submodule pointer, look at local branches in that checkout. The hub pointer was moved off an unpushed commit this way; nothing was lost.

In the code: `.skogai/src/skogfleet/src/utils/hcCommands.ts` (`buildClaudeLink`), `.skogai/docs/hc.md`; `~/.local/share/applications/claude-code-url-handler.desktop`.
