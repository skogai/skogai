# projects

One JSON file per project. `skogai project ls` lists them with their tasks, and `skogai task` creates a task in one and starts an agent on it.

```json
{
  "about": "One line for `skogai project ls`",
  "repo": "skogai/cli",
  "cwd": "~/skogai/.skogai/src/cli",
  "agent": ["claude"]
}
```

- `cwd` is the checkout on this machine. `agent` is the command that starts a worker; its first message is added as the last argument.
- **This folder is public.** The file of a private project goes in `~/.config/skogai/projects/`, which is read too and wins when both have the name.

## Tasks

A task is a GitHub issue in the project's repo. Its label and assignee are its whole state, so any agent can take over by reading the issue.

| State | Label | Assignee | Next |
|---|---|---|---|
| triage | `needs-triage` | | approve it: replace the label with `ready-for-agent` |
| ready | `ready-for-agent` | | `skogai task start <project>#<n>` |
| working | `ready-for-agent` | yes | the worker runs `skogai task report` |
| human | `ready-for-human` | | read the last comment: review the result, or answer and set `ready-for-agent` again |

- **`ready-for-agent` is Skogix's approval to start.** An agent sets it, or uses `skogai task new --ready`, only when Skogix asked for that task.
- `start` refuses an issue written by anyone but the account `gh` is signed in to, because anyone can open an issue on a public repo. `SKOGAI_TASK_AUTHORS` adds more accounts.
- A worker gets its own git worktree, `tmp/task-<n>` in the checkout, on the branch `task/<n>`, and an `hc` terminal named `<project>-<n>`. At most two task workers run at once.
- `start` exits 1 when the worker waits at a question, such as whether to trust the folder. The task stays claimed; a person answers with `hc attach <project>-<n>`. Claude Code can ask about trust the first time in a project, and for a submodule it asks about the git folder under `.git/modules/`.
- `report` comments on the issue, hands it back and tells `skogai-orchestrator`, also when that runs on another machine `hc` is connected to. It prints who it told, or that nobody was. Read a report with `skogai task show <project>#<n>`. Whoever gets the report checks the result before merging, then removes the worktree with `git worktree remove`.
