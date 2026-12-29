# workspace

One JSON file per workspace, like a tmux session script. `skogai workspace up infra` opens it in the Herdr window.

| tmux | Herdr | in the file |
|---|---|---|
| session | space | the file name |
| window | tab | an entry in `tabs` |
| split pane | split | an entry in a tab's `split` |
| `send-keys` | a command, then a shell | `run` |

```json
{
  "about": "One line for `skogai workspace ls`",
  "cwd": "~/dev/thing",
  "tabs": [
    { "name": "shell" },
    { "name": "server", "run": "mise run dev", "split": [{ "dir": "right", "run": "mise run logs" }] },
    { "name": "api", "cwd": "~/dev/thing/api", "run": "claude" }
  ]
}
```

- `run` is a shell command. When it ends, the tab stays with a shell in it. Without `run` the tab is a plain shell.
- `split` divides the tab's first pane to the `right` or `down`, in the tab's folder.
- `up` only makes tabs whose name is missing, so it is safe to run again; it does not change a tab after an edit here. `down` closes only the tabs named here.
- These files are public, like the rest of the hub: no secrets in `run`.

## Standing agents

An agent that must always be up and get replies from Steer is not a tab here. It is a pane in
`../herdr/panes.json` with the workspace as its `space`; the herdr timer keeps it alive, and `up`
starts it too. `../herdr/README.md` says when a workspace earns one.
