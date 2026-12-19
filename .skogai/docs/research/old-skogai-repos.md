# What the old skogai repos mean

Research for question 3 in [overview-questions.md](../overview-questions.md), read from the repos on GitHub on 2026-12-12. Line numbers are for the commits in [Sources](#sources).

The names describe **layers**, not projects. `dash` and `dot` are file-safe spellings of a path: `/skogai` starts with a slash, `.skogai` starts with a dot.

| Name | Stands for | Scope | State today |
|---|---|---|---|
| `dot-skogai` | `.skogai` | One user or one repo | The old repo holds the content. The newer one is a placeholder. |
| `dash-skogai` | `/skogai` | The whole machine, shared by all users and agents | The `skogai2` copy is the newer one. The `skogai` copy is archived. |
| `skogai-core` | The agent plugin | One agent session | Two unrelated things have used the name, see below. |
| `skogai/skogai` | The hub | All repos | Rebuilt from scratch in 2026-11. This repo. |

## dot-skogai: what each place carries with it

- It began as `$HOME/.skogai`, the only real folder in the system, next to one `$HOME/.<agent-name>` folder per agent [1:13].
- It later got a second job: a submodule that bootstraps SkogAI in any project [1:15].
- The newer repo keeps only that intent, "the bootstrap folder any project can drop in", and says it is empty [2:3-5].
- You decided on 2026-10-09 to keep it. It waits for an installer that does not exist yet [3:39].

## dash-skogai: what everyone on the machine shares

- It is the shared workspace that other repos install config and tools from: "infrastructure, not a project" [4:3-5].
- The placement test was: if other repos, users or agents need it globally, it belongs here, otherwise it does not [5:20-22].
- People and agents are ordinary Linux users in the `skogai` group. New files inherit that group, so they can work on the same files [6:19].
- Agents coordinated through one shared SQLite database, `coordination/coord.db` [7:18]. Any agent on the machine could use it, whichever provider it came from.
- `/skogai` plus the CLI replaced `~/.skogai` as the shared layer, so that repos are self-contained and not tied to one machine [3:35-37].

## skogai-core: how an agent session plugs in

1. **The `skogai/skogai-core` repo**, archived. A Claude Code plugin marketplace [8:5] around a routing skill: every file has one job, and routing files only say where to go next [9:14-24].
2. **The `skogai-core` plugin** in `skogai2/marketplace`. It acts on Claude Code hook events [10:3], logs each one as a JSON row [10:5], and appends every finished turn to `.skogai/journal.md`, called "diff as handover" [10:6].

This hub now has a plugin called `skogai-events` enabled, and it commits a turn journal in the same way. The name `skogai-core` is not used here.

## skogai/skogai: where things are found and decided

- The earlier repo with this name is now `skogai/skogai-nov10`, archived. It called itself the "knowledge and routing layer". The control plane that ran things was a separate repo, `core` [11:25].
- `skogai2/skogai` is a different repo: the place where you and Claude plan and delegate [12:7].
- Its orchestration guide says a work order states *what* to do: intent, inputs, deliverables and boundaries. The orchestrator decides *where* and *how* it runs [13:13].

## What this says about question 3

This part is a reading of the sources, not something they state.

- **Remote first.** The remote is the only source of truth and every local checkout is disposable, with the machine rebuilt from `archinstall` each time [3:27-30]. That matches your answers to questions 2 and 4.
- **Work lives with the repo that owns it.** The same decision says to send each change to the repo it belongs in [3:32]. The hub then keeps routing, decisions and work that spans repos.
- **A thread should not depend on T3.** The parts you describe have each existed: a work order for the why and what, the journal as handover, and a shared place agents coordinate through. No source here joins them into one thread with branches.
- **Markdown files in the repo fit as the first version.** They work with every agent, and the repo's remote keeps them.

Not settled by the sources: what format a thread has, and who may close one.

## Sources

| # | File | Commit |
|---|---|---|
| 1 | `skogai/dot-skogai` `projects/navigate-skogai/navigate-skogai/references/dot-skogai.md` (private) | `973dc2aca2` |
| 2 | `skogai2/dot-skogai` `SKOGAI.md` | `78bf9ff45b` |
| 3 | `skogai2/skogix` `.skogai/decisions/0005-dash-and-dot-skogai.md` | `6bce7e758d` |
| 4 | `skogai2/dash-skogai` `SKOGAI.md` | `53889926db` |
| 5 | `skogai/dash-skogai` `SKOGAI.md` (private, archived) | `7e7132c329` |
| 6 | `skogai/dot-skogai` `projects/navigate-skogai/navigate-skogai/references/dash-skogai.md` (private) | `973dc2aca2` |
| 7 | `skogai2/dash-skogai` `README.md` | `53889926db` |
| 8 | `skogai/skogai-core` `CLAUDE.md` (archived) | `5dfb6c1d6c` |
| 9 | `skogai/skogai-core` `skills/skogai-core/SKILL.md` (archived) | `5dfb6c1d6c` |
| 10 | `skogai2/marketplace` `plugins/skogai-core/README.md` | `7c814cacdb` |
| 11 | `skogai/skogai-nov10` `SKOGAI.md` (private, archived) | `01732d45b8` |
| 12 | `skogai2/skogai` `AGENTS.md` | `d836c2e8c8` |
| 13 | `skogai2/skogai` `orchestration/README.md` | `d836c2e8c8` |
