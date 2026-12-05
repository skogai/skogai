---
name: "basic-memory"
description: "Basic Memory layered onto skogai as a machine-queryable semantic substrate"
---

- Being layered on top of the existing skogai system, not replacing it
- The skogai project at /root/basic-memory-skogai is confirmed active and separate from main
- Architectural vision: Notion as human-facing hub, Basic Memory (skogai project) as machine-queryable semantic substrate, skogai backend emitting write_note/edit_note as a secondary write target
- skogai project contains three desktop-build curriculum notes (Modules 1–3: zsh, kitty, tmux) following a consistent build_module note type
- schema_infer on build_module returns a clean Picoschema with status and part_of/precedes relations at 100% consistency
- Subtractive design preference — no schema until usage reveals one — is already reflected in project usage
- basic-memory-list_directory works reliably at root depth, but subdirectory traversal and depth > 1 are broken system-wide across all five projects (.local/src/claude, dash-skogai, dot-skogai, main, skogai)
- Deployment direction: the bulk of basic-memory will run "globally" rather than per-repo; interested in workflows, skills, and a permanent Postgres backend rather than per-machine SQLite
- Planned shape: one permanent basic-memory instance on the Cloudflare portal holding a directory per repo (./<repo>/); containers either sync on a commit action or just run ephemeral SQLite at runtime
- The permanent Postgres-backed instance is now actually running — basic-memory + pgvector Postgres as rootless podman quadlet services on skogix-workstation, reached through the skogai-mcphub gateway as [[skogmcp]]
