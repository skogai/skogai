# AGENTS.md

Guidance for coding agents (Claude Code, Codex) working in this repository. `CLAUDE.md` only points here.
This file provides guidance to Codex (claude.ai/code) when working with code in this repository.

## What this repo is

`skogai/skogai` is the root/hub repo for the SkogAI setup (`$SKOGAI` = `/home/skogix/skogai`). It holds almost no code of its own yet. It is a young repo (a handful of commits) being rebuilt from a minimal base, so treat everything as early-stage and add things only when asked.

## Layout and conventions

- Repo-specific material lives under `.skogai/`, not the repo root:
  - `.skogai/config/`: tool config. `.skogai/config/mise.toml` is the real mise config.
  - `.skogai/docs/`: docs (e.g. `docs/research/lod.md`). Keep using this location instead of adding a top-level `docs/`.
  - `.skogai/src/`: upstream and component sources as git submodules (see `.gitmodules`); `agentmail` is the `agent+repo@skogai.se` mail Worker, see its `AGENTS.md`.
- mise only reads `.skogai/config/mise.toml` when `MISE_DEFAULT_CONFIG_FILENAME=.skogai/config/mise.toml` is already in the environment before mise starts. On this machine it is set in `~/.config/environment.d/50-skogai-mise.conf` (needs a re-login). The same line in the root `mise.toml` `[env]` only reaches child processes, not mise's own config discovery. Put tool/task/deps changes in `.skogai/config/mise.toml`, not the root `mise.toml`.
- Tasks for agents carry the tag `agent` (our own convention; mise gives tags no meaning). Find them with `mise tasks ls --tag agent --json`, run them with `mise run --tag agent`.
- `.claude/settings.json` has a `SessionStart` hook that writes `eval "$(mise hook-env -s zsh)"` to `$CLAUDE_ENV_FILE`, so Claude Code's Bash commands get the project's mise tools and `[env]`.
  - `.skogai/src/`: upstream sources vendored as git submodules (currently `.skogai/src/mise` → `git@github.com:skogai/mise.git`, branch `main`).
- mise only reads `.skogai/config/mise.toml` when `MISE_DEFAULT_CONFIG_FILENAME=.skogai/config/mise.toml` is already in the environment before mise starts. On this machine it is set in `~/.config/environment.d/50-skogai-mise.conf` (needs a re-login). The same line in the root `mise.toml` `[env]` only reaches child processes, not mise's own config discovery. Put tool/task/deps changes in `.skogai/config/mise.toml`, not the root `mise.toml`.
- Tasks for agents carry the tag `agent` (our own convention; mise gives tags no meaning). Find them with `mise tasks ls --tag agent --json`, run them with `mise run --tag agent`.
- `.Codex/settings.json` has a `SessionStart` hook that writes `eval "$(mise hook-env -s zsh)"` to `$CLAUDE_ENV_FILE`, so Codex's Bash commands get the project's mise tools and `[env]`.
- Secrets: fnox is the source (`[secrets.fnox]` in `.skogai/config/mise.toml`, definitions in the root `fnox.toml`). A task receives a secret only by listing it in `secrets = [...]`, and `mise x --secrets KEY -- cmd` grants one key to one command. Secrets are age-encrypted in `fnox.toml`; the private key `~/.config/fnox/age.txt` must exist on any machine that decrypts them and is not in git or dotfiles tracking. Never commit plaintext secrets. See `.skogai/docs/research/fnox-secrets.md` for providers and dotfiles integration. `mise secrets ls` shows what is injectable. The old `config/config.json` was removed from the repo because it held credentials.

## Running, delegating and waiting

Use `hc` (herdr-core) for slow commands, sub-agents and waiting, never `sleep` or one-shot `-p` agents. See `.skogai/docs/hc.md`.

## Commands

```sh
mise config ls                      # verify .skogai/config/mise.toml is listed
mise deps                           # [experimental] runs [deps]; git-submodule auto-inits submodules
git submodule update --init --recursive   # manual alternative
```

There is no build, lint, or test setup in this repo. `.skogai/src/mise` is a full Rust project with its own `AGENTS.md`. Read that file before working inside the submodule, and commit there, not here.

## Direction

The goal is a `skogai` program installed through mise's `packslip:` backend, with completions from its usage spec; see `PROJECT.md`. Context and docs for agents follow the plan in `.skogai/docs/research/lod.md`: keep context files short and hand-written with only facts an agent can't work out itself, route at most one level deep, and generate symbol outlines instead of writing them by hand.

## Agent skills

The skills read fixed `docs/agents/` paths, so the root `docs` is a symlink to `.skogai/docs`.

### Issue tracker

GitHub Issues on `skogai/skogai`, through `gh`. See `docs/agents/issue-tracker.md`.

### Triage labels

The seven default labels, each named after its role. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: root `GLOSSARY.md`, with decisions in `DECISIONS.md` instead of ADRs. See `docs/agents/domain.md`.

### External peers

`auto`: a Claude or Codex peer chosen from the host family. See `docs/agents/cross-model.json`.
