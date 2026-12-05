---
name: "tooling"
description: "Skogix's tooling stack, environment, and technical preferences"
---

- Arch Linux power user
- Prefers Python with uv for versioning and package management
- Avoids JavaScript/TypeScript when possible
- Deep experience with AIChat, Aider, CrewAI, and the OpenAI API
- Nushell under active consideration given structured pipeline advantages and existing ~400 jq files
- Self-hosted infra stack: Zitadel (main auth/IAM), Pangolin, Headscale, and Vaultwarden as core/stable pieces; other services rotate week to week
- Workstation only: uninstalled NetworkManager (dislikes its CLI practices/help and naming; it got in the way of pfSense/homemade DNS setup); using systemd-networkd there to learn systemd deeper. Laptop and everything else stays on NetworkManager (archinstall default, Bluetooth just works)
- Keyboard layout: home-made programmer US-Dvorak on a Nordic keyboard with Swedish input (previously plain Dvorak)
- Keyboard-first/vim-centric workflow: i3wm with custom vim bindings, zsh, kitty, tmux; has lived mouse-free in terminal+browser for months
- Long-time Vimium (or similar) browser user; currently on Chromium; tried qutebrowser but missed extensions, plans to retry once Bitwarden CLI works as wanted
- Maintains skogcli, own CLI for window/monitor/workspace/toggle control
- Primary environment is Linux with an X11-based workflow; prefers Xorg over Wayland
- Terminal-first stack: i3, tmux, Neovim (LazyVim), zsh, qutebrowser, fzf-lua, with a goal of keeping as much work as possible inside a TUI
- Works with NVIDIA CUDA on a GTX 1070
- Maintains automation through Ansible and systemd user services
- Has no mouse and cannot copy-paste text out of the Claude desktop app; long commands must be typed by hand
