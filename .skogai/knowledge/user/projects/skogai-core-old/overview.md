---
name: "overview"
description: "SkogAI/infrastructure rebuild — scope, systems inventory, current state, and what's next"
---

## Purpose & scope

- Skogix is a technically deep builder managing a large personal infrastructure and tooling ecosystem.
- Overarching goal: transitioning from an intentional ~4-month experimental/exploratory phase — deliberately breaking things, testing approaches, accumulating scale — into a clean, deliberate rebuild on solid foundations.
- Key domains: self-hosted infrastructure, AI agent tooling, dotfiles/developer environment automation, and custom DSL/notation systems.

## Infrastructure

- Multiple sites running pfSense, Pangolin (tunneled reverse proxy with Traefik + Gerbil + Newt + WireGuard), Zitadel (OAuth/OIDC IdP), and Proxmox with associated container clusters, VPN, DNS, and self-hosted services.
- A fleet of Proxmox VMs, each increasingly acting as a container host, with Docker Swarm under evaluation as an orchestration layer.

## SkogAI

- SkogAI is a GitHub organization (`skogai/`) containing the core AI tooling project.
- Key repos: `skogai/skogai`, `skogai/skogwork`, `skogai/skogai-routing-v2`, `skogai/skoghooks`, `skogai/skogharness`, `skogai/mcphub`, `skogai/codex`, `skogai/systemd`, `skogai/cloudflare`, `skogai/skogai-api`.
- SkogAI includes dynamically created per-session Unix users with complementary home environments and custom agent shell environments.
- A structured methodology document (v0.1) exists in Notion covering goal axes, problem taxonomy, and eight state dimensions for tracking project intelligence.

## GitHub footprint

- Very large — hundreds of repositories with a small core of daily-use and actively developed repos; the rest are forks with minor changes.
- A massive shell history corpus and approximately 1,080 CLAUDE.md files distributed across multiple drives and directories.

## Cloudflare

- Account ID `ae931e241550e8326149eeda10ada60d`.
- Active D1 databases: `shame-db` (tables: `matches`, `match_players`), `skogai-api-db` and `skogapi-db` (both containing a `tasks` table — potential duplicates or rename artifacts).
- R2 buckets: `rosa-helikopter`, `skogai`, `skogedge-archive`.
- 12 KV namespaces present, mostly suspected test resources.

## Workstation build

- Building a complete i3wm + X11 desktop on Arch Linux, treated as both a real infrastructure build and a deep-learning exercise.
- Pre-WM stack settled as zsh → kitty → tmux (in that order, with documented rationale).
- 14-module curriculum tracked in Notion.
- Python via `uv` is the preferred scripting language; JS/TS is avoided.

## Notion workspace

- SkogAI methodology page at ID `3d3d9ad9db9d81768c21df7692a4b8b1` (root level, no dedicated parent yet).
- Workstation project hub at `3a7d9ad9-db9d-81eb-bb95-e32cb665dfb8`, with child pages: Course Material (`3a7d9ad9-db9d-818a-8e82-d2dbc27cbedb`), Environment & Preferences (`3a7d9ad9-db9d-81e4-93ef-f3c4492311b9`), CLAUDE.md Index (`3a7d9ad9-db9d-8172-a2fc-fb4469cf7160`).

## Current state — as of the most recent sessions; re-verify before relying on it

- Rebuild transition: the experimental phase is complete; Skogix is at the inflection point of deciding approach (full clean rebuild vs. in-place consolidation) and the first concrete unit of work (archinstall-to-workstation automation, SkogAI core, multi-site infrastructure, or an inventory pass). These orienting questions were left open at the end of the most recent infrastructure conversation.
- Workstation Module 1 (zsh) completed — `.zshrc` drafted with subtractive philosophy, plain `source` over plugin manager, pacman-installed plugins (`zsh-autosuggestions`, `zsh-syntax-highlighting`), `compinit -C`, syntax-checked and runtime-tested, committed to `/home/claude/dotfiles` scratch repo. Module 2+ (kitty, tmux, Xorg, i3, etc.) pending.
- Cloudflare resource inventory complete; `skogai-api-db` and `skogapi-db` flagged as potential duplicates for resolution. Row-level data not yet needed.
- Docker Swarm evaluation: architectural analysis complete including overlay networking, Proxmox SDN integration, and full request-flow mapping through the existing stack. No implementation decision recorded yet.
- SkogAI Notion methodology doc created at workspace root; needs to be moved to a proper parent page when a SkogAI Notion home is established.

## On the horizon

- Resolve the rebuild approach decision and select the first concrete unit of work for the clean rebuild phase.
- Continue the workstation curriculum: kitty (module 2), tmux (module 3), then Xorg/display, i3 core, status bar, launcher, notifications, compositor, screen locking, screenshots/clipboard, autostart, dotfiles as git repo, theming.
- Open question: proceed in strict build-dependency order vs. prioritize daily-usability feel first.
- Establish a dedicated SkogAI home in Notion and relocate the methodology page under it.
- Resolve the `skogai-api-db` vs. `skogapi-db` duplication.
- Decide whether to introduce Proxmox SDN between pfSense and Swarm's overlay for centralized VM-level network management.
- Address the 10 open design questions in section 10 of the SkogAI methodology document.
