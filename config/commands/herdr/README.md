# herdr

Named agent terminals in Herdr, and the Herdr App mod package from the `.skogai/src/herdr` submodule.

| verb | what |
|---|---|
| `skogai herdr up [NAME...]` | start the agents in `panes.json` that are missing, and show each as a named tab; without names, all but the crew |
| `skogai herdr crew on\|off` | open or close the sleeping crew panes; off by default |
| `skogai herdr panes` | is each named agent up or asleep; exits 1 if not |
| `skogai herdr install` | run the submodule's `mise run install` into `$HERDR_APP_HOME` (default `~/.config/herdr-app`), then `steer init --herdr-mods` where Steer is installed, then `up` where the timer below is enabled; `skogai update` runs this |
| `skogai herdr check` | run the submodule's `mise run check` (`herdr-app check` on the prefix mod) |

The installer is idempotent. It upgrades files from its own older versions and
refuses to overwrite edited files or conflicting keys. Try it elsewhere with `HERDR_APP_HOME="$(mktemp -d)" skogai herdr install`.

## Steer in the window

Steer's repo owns its mods, themes and `steer` layout, so nothing here copies
them; `install` only runs Steer's own installer. The submodule adds the way in:
`ctrl-space` then `s` (deck), `d` (Quick Dump) or `S` (the Steer layout and
back), and the keys of the `steer` layout. The entries are hidden without Steer.

## Named panes

`panes.json` lists them: hc name, folder, command, and an optional first message
file, or a `template` instead of the command (see the crew below). The names matter, because Steer finds its agents by them:
each Steer workspace sends its card replies to one orchestrator, and
`skogai-recovery` is the rescuer of both.

| Steer workspace | orchestrator | owns |
|---|---|---|
| `skogai` | `skogai-orchestrator` | the hub, the CLI, and every other repo, through temporary workers |
| `infra` | `infra-orchestrator` | `skogai/podman` and `skogai/cloudflare` |

A pane's `space` overrides the file's. To add a workspace, add its pane here and
run `steer init --workspace <id>:<Label>:<id>-orchestrator`. The other tabs of its space are in `../workspace/<id>.json`. One earns its place
by needing its own credentials or priorities; a repo alone does not.
`infra-orchestrator` starts with no MCP servers, to save memory.

`up` is safe to run again. It leaves a live agent alone, and types the command
back in where a reboot left only a shell. The tabs go in the local space of that
name, which `up` makes if the open window lacks it; closing a tab ends its agent. With no window open the agents
still start; run `up` again to show them.

### The fleet crew

The 17 skogfleet crew members can have a pane each in the `fleet` space, in `~/dev/fleet`. They are **off**
until you ask: `skogai herdr crew on` for all, `skogai herdr up rm-recce` for one, `skogai herdr crew off`
to close the sleeping ones. The timer and `skogai update` never open them. A pane with a
`template` starts **asleep** (the `asleep` script): a small prompt that holds the name and uses almost
no memory. Running agents for all of them would not fit on this machine, so wake only the ones you need.

- **Wake:** press Enter in the pane, or `hc send rm-recce "<task>"`. The agent gets its hc template and
  the task as its first message. After that the same `hc send` talks to the running agent.
- **Back to sleep:** end the agent (`hc send rm-recce /exit`, or `/quit` in Codex and pi). An agent that
  fails to start also falls back asleep, with its error still on the screen.
- `hc run --name rm-recce` is refused, because the pane holds the name.
- After a reboot the crew is off.

The templates come from `npm run crew:install` in `.skogai/src/skogfleet`; a pane reads its template
when it wakes, so a changed one needs no restart.

`units/skogai-herdr-up.timer` runs it two minutes after login or boot, once `hc`
has restored its own terminals, and then every 5 minutes, so a closed agent comes
back before Steer gives up on a message (about 15 minutes). To keep one closed,
stop the timer first: `systemctl --user stop skogai-herdr-up.timer`.

Enable it only on the machine whose Steer uses these names. Install it with:

```sh
systemctl --user enable --now ~/skogai/config/commands/herdr/units/skogai-herdr-up.timer
systemctl --user link ~/skogai/config/commands/herdr/units/skogai-herdr-up.service
```

`orchestrator.md` also tells the orchestrator to hand infrastructure work to
`infra-orchestrator`, and work for any other repo to a temporary worker there. A running orchestrator keeps the instructions it started
with; send it the changed file, or restart it.

Neither agent is started with `--continue`: that would resume whichever session
was last used in `~/skogai`, not the agent's own.
