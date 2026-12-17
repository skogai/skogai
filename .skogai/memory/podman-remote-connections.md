---
name: podman-remote-connections
description: "skogix-laptop podman remote connections to the workstation and skogix-1080, and the ssh gotchas that broke them"
metadata:
  node_type: memory
  type: project
  originSessionId: 5fe67e6c-2c3f-4a93-8c17-11b7f36527c1
  modified: 2026-12-16T23:52:00.119Z
---

Set up 2026-12-16/17 on skogix-laptop: `podman system connection` entries `workstation` (default, skogix@skogix-workstation, `--identity ~/.ssh/id_ed25519`), `skogix-1080-skogix` and `skogix-1080-aldervall` (10.10.0.47, no identity, so podman uses ssh-agent). Each remote needs `systemctl --user enable --now podman.socket`.

Gotchas:
- Podman's Go ssh (also with `--ssh native`) refuses the whole `~/.ssh/known_hosts` if any line is `ssh-mldsa44-ed25519`. Skogix removed those lines; OpenSSH may re-add them on later connects.
- `--identity` pointing at a passphrase key (`id_rsa`) fails with `bcrypt_pbkdf: empty password`; leave identity empty to use the agent.
- 10.10.0.47 accepts only the agent's RSA key, not id_ed25519, so those connections break when the agent is empty.

**Why:** these took several rounds to diagnose. **How to apply:** check these first when a podman remote connection fails. See [[skogfences]].
