## Infrastructure repos

Two repos own this setup. Before the matching work, read the repo's instructions and use its tasks. They come before a vendor's setup command, a raw API call or a new token.

Use the active hub (`$SKOGAI`, normally `~/skogai`) and the current user's home (`~`). If a checkout is missing, locate it by repository name before proceeding.

| Work on | Repo | Start with |
|---|---|---|
| Cloudflare, `skogai.se`, DNS, tunnels, Access logins, Workers, email routing, putting anything on the web | `skogai/cloudflare` at `$SKOGAI/.skogai/src/cloudflare` | its `AGENTS.md`, then `mise tasks` there. Changing tasks are dry runs until `--apply` |
| Containers, podman, quadlets, self-hosted services, `skognet-*`, Tailscale serve | `skogai/podman` at `~/.config/containers/systemd` | its `SKOGAI.md`, then `mise tasks` there |
