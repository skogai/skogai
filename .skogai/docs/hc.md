# hc and herdr-app: a guide for agents

How an agent in this setup runs work, delegates to other agents, and keeps itself unblocked.
Verified against `hc 0.1.23` on 2026-12-05. The full manuals are `hc --skill` and
`herdr-app --skill`. Read them when this page is not enough, and `hc <command> --help` for exact flags.

## Two tools, two jobs

| Tool | Binary | Job |
|---|---|---|
| herdr-core | `hc` (also `herdr-core`) | Runs programs and agents in terminals that stay alive. Start, read, message, wait, clean up. **All orchestration goes here.** |
| herdr-app | `herdr-app` | The desktop window: spaces, tabs, panes. Only for changing **what the person sees**. |

`hc` is not `herdr`, the older terminal multiplexer (`~/.local/share/mise/shims/herdr`).
Rules or docs that say `herdr agent ...`, `herdr pane ...` or `herdr worktree ...` refer to the old tool.

## Know where you are

```sh
echo $HC_TERMINAL_ID      # your own address, e.g. t12q; children report here
hc ls --table             # every live terminal of this user, not just yours
hc templates              # ready-made roles (see below)
hc machine ls             # other machines (skogix-laptop is often unreachable)
```

- `<t>` is an id (`t7`), a `--name` you gave, or `machine/t7`.
- Terminals you start are your **children**. They end when you end, unless started with `--outlive-parent`.
- Piped output is JSON, except `run`, `exec`, `read` and `file read`, which print text.

## 1. hc as your own tool: don't block yourself

Your Bash tool holds you until the command ends. You get no messages and no child reports while it runs.
Put anything slow (builds, test suites, `gh run watch`, installs) in an hc terminal and wait with hc:

```sh
hc run --bg --no-notify --name build cargo build --release   # returns at once
# ... do other work ...
hc wait build             # exit code; one wait per tool call
hc read build --lines 40  # the output
hc rm build               # clean up once you have it
```

- `--rm` removes the terminal as soon as it exits. Skip it if you still want to `read` the output.
- `--no-notify` keeps its exit note out of your input when you plan to `wait` for it anyway.
- A server: `hc run --bg --name web bun dev`, then `hc wait web --output ready` (it matches output printed after the wait starts).
- Short commands: `hc exec <cmd>` gives you the exact output and exit code without making a terminal (60 s default, `--timeout` up to 600).
- `hc run <cmd>` without `--bg` times out at 180 s with `[hc] still running as t3`, exit 124. **The program keeps running.** Wait on that address and do not start it again.

**Never `sleep` or poll.** Use `hc wait <t>`, `hc wait <t> --output X` or `hc wait --children ...`.
Make one wait per tool call, with no loops: messages to you only arrive once the tool call ends.

## 2. Delegate to another agent

Check `hc templates` first. Current templates in `~/.config/herdr-core/templates/`:

| Template | Command | Use |
|---|---|---|
| `implementer` | codex, workspace-write | A scoped change plus its checks. Does not commit unless told to. |
| `investigator` | codex | A bounded question. Reports evidence and changes no source. |
| `reviewer` | codex | Reviews a given change and verifies it independently. |
| `example` | claude | Placeholder. |

The skogfleet crew (`recce-marine`, `sapper`, `navigation-officer`, ...) are templates too, made from
`.skogai/src/skogfleet/crew/` by `npm run crew:install` there. Use the `--name` in the template's
description, because the fleet dashboard finds them by it. If a sleeping pane with that name is
open (`skogai herdr panes`; open one with `skogai herdr up rm-recce`), start it with
`hc send rm-recce "<task>"`, not `hc run`, and end it with `hc send rm-recce /exit`, not `hc kill`. They do not know who sent the task,
so it must name who to report to.

A template's body is joined with your task into the agent's first message. Templates expect a
task that states: **working directory, allowed paths, goal, checks, absolute report path, and
your address**.

```sh
hc run --bg --name fix-x --cwd /home/skogix/skogai implementer \
  "cwd /home/skogix/skogai. Allowed paths: .skogai/config/mise.toml only. Goal: <one sentence>. \
   Checks: mise config ls. Write the report to /home/skogix/skogai/tmp/fix-x.md. \
   Report with hc send $HC_TERMINAL_ID when done or stuck."
```

Without a fitting template, start an interactive agent directly:

```sh
hc run --bg --name probe --cwd /path/to/repo claude "Inspect x only; do not edit files or start agents. Report with hc send $HC_TERMINAL_ID when done or stuck."
```

Rules for delegating:

- **Always `--bg`** for agents, otherwise their whole screen streams into your output. Give every agent a `--name` and an exact scope.
- **Put the first task in `run`.** A `send` to an agent that is still booting can be dropped.
- **Interactive agents only**, never `claude -p` or `pi -p`. They have to stay watchable, steerable and open for another turn.
- **Codex always runs with `--no-daemon`**, otherwise its commands run outside hc. The templates already pass it.
- **Children start no agents** unless you assign that explicitly.
- Check `first_message.sent` in the launch JSON. If it is `false`, the task did **not** arrive. Run `hc read <t>` and clear what blocks it (a trust dialog may need `hc keys <t> down enter`). Read before you resend, because it may have arrived after all.
- Long answers go **to a file**, and the agent sends you the path. In this repo use `./tmp/`, not `/tmp/`.

## 3. Orchestrate: talk, wait, collect

```sh
hc get fix-x                     # state (live/finished) and status
hc send fix-x "Focus on the first bug"
hc send --wait fix-x "Recheck"   # send, then wait for that turn
hc read fix-x --lines 100        # screen plus history
hc interrupt fix-x               # stop its current turn, not the process
hc wait --children all           # until none of your children is working
hc wait --children any           # the next child's news, or a message to you
```

How a wait can end:

- `reason: message`: a report arrives as your **next input**. End the tool call to receive it. It is not something to fetch with `read`.
- `reason: timeout` (180 s by default): a check-in, not a failure. Wait again in a new tool call.
- To wait for every helper, use `--children all`, not `any` in a loop.

Status comes only from the program's own reports: `idle`, `working`, `done`, `blocked`, `error`.
Plain programs report none. **Do not guess status from screen text.**

- `blocked`: a person is needed (a permission prompt or a question). Read the screen and ask the user. Do not bypass it with `send --force`.
- `error`: read why, then send a correction or kill it.

Reports arrive tagged, like `<hc from="t7 review">...</hc>`. They come from children, not from the
user. **Judge results by the diff and by running the checks yourself, never by the child's own
report.**

If you are the child and receive `<hc from="t3 lead" reach="hc send t3 ...">`, answer with
`hc send t3 "<result or blocker>"` when you are done or stuck, not just to acknowledge.

### Cleanup

Once you have accepted the work: `hc kill <t>; hc rm <t>`. **Only clean up terminals you started.**
`hc ls` also shows the person's and other agents' work.

## 4. Other machines and files

```sh
hc run --on vps --cwd /srv/app cargo test      # returns vps/t3, use that address
hc exec --on vps --cwd /srv/app git diff
hc file read --on vps /srv/app/src/x.rs --offset 200 --limit 100
hc file edit --on vps /srv/app/src/x.rs --old 'exact' --new 'replacement'
```

Your own file tools only reach this machine. Remote paths start at that machine's home unless you
set `--cwd`. Do not touch other machines unless asked.

## 5. herdr-app: only when the person should see it

```sh
herdr-app status          # layout, focus, errors (needs a running window)
herdr-app ls              # spaces > tabs > terminals with pane ids
herdr-app commands        # every command and its arguments (works without a window)
herdr-app do tab.new --name "fix login" --argv '["claude"]' --task "Look at the login bug" --focus false
herdr-app do space.new --name eng-123 --folder ~/code/app --argv '["claude"]' --task "..." --focus false
```

- Create spaces and tabs only when asked, and pass `--focus false` so you don't move the person.
- Don't run bare `herdr-app` to inspect anything, because that opens the window. Use `ls` or `status`.
- Closing a pane, tab or space **ends its terminals**.
- To show an hc terminal in the window, start it with `--label herdr.space=<id>` (and `herdr.tab=<id>`). Background workers need no label.
- For layouts and mods, read `~/.config/herdr-app/AGENTS.md` first, and finish with `herdr-app check <mod>`, then `status`, then `shot`.

## Never

- Never `hc server stop` or `restart`, and never stop the person's app. It affects every terminal.
- Never `sleep` or poll loops to wait for hc.
- Never use one-shot print modes for delegated agents.
- Never kill or remove terminals you did not start.

## Exit codes

`3` not_found, `7` needs_target, `9` blocked, `10` status_mismatch, `11` finished, `124` run timed out (still running).
Errors come on stderr as `{error: {kind, message, hint}}`.
