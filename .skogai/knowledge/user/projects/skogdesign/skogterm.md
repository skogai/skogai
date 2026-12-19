---
name: "skogterm"
description: "SKOGTERM terminal UI — purpose, stack, current build state, and the pending theme-pack merge"
---

## Purpose & stack

- Skogix is building SKOGTERM, a terminal UI project designed to be deployable to Cloudflare Pages
- Stack: React, Babel-in-browser, JSX, TypeScript (for theme files), Cloudflare Pages
- Build approach: self-contained HTML bundle with base64/gzip-embedded assets
- The project supports multiple agent themes and includes a theme switcher
- A key design interest is rich, detailed theming (palette, ANSI colors, banner art)

## Current state

- A verified, deployable build (`skogterm-verified.zip`) has been confirmed clean: all 57 embedded assets in the self-contained `SKOGTERM.html` bundle decode and decompress correctly, and all JSX/JS source files pass Babel syntax validation
- A separate design-exploration pack exists containing seven richer agent themes (skogai-cyberpunk, dot, claude, goose, amy, nelson, mimir) plus `design-canvas.jsx` and `tweaks-panel.jsx` components
- Those richer themes use a more detailed theme format than what is currently wired into the live app's `agents.jsx` — they are not yet merged
- `skogaiterm.zip` and the Remix zip are byte-identical; `skogai-term.zip` is a distinct, unmerged design pack

## On the horizon

- Merging the richer theme pack from the design-exploration zip into the live app's theme switcher has been identified as a logical next step

## Key learnings

- The project had no actual corruption — apparent brokenness was surface-level: incomplete drop-in snippets caused expected TypeScript import-path errors, not damage
- Packaging artifacts can look alarming without being broken — worth keeping in mind
- The richer theme format (palette + ANSI + banner art) is more expressive than the current live format; any merge will require reconciling these schema differences in `agents.jsx`
