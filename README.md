<h1 align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset=".github/assets/banner-dark.svg">
    <img src=".github/assets/banner-light.svg" alt="skogai" width="860">
  </picture>
</h1>

<p align="center"><strong>skogai/skogai</strong></p>

<p align="center">
  <a href="#quick-start">Quick start</a> •
  <a href="#usage">Usage</a> •
  <a href="#what-is-in-the-repo">What is in the repo</a> •
  <a href="#contributing">Contributing</a>
</p>

## Quick start

You need git and mise, version `2026.10.4` or newer, activated in your shell.

```sh
git clone https://github.com/skogai/skogai.git
cd skogai
mise install
mise use -g argc jq yq usage   # the hub's commands need these
skogai --help
```

The last command prints the help for `skogai`, generated from its usage spec.

## Usage

| Command | What it does |
| --- | --- |
| `skogai --help` | Prints the help |
| `skogai usage` | Prints the usage spec, for agents and tools |
| `skogai commands` | Lists the hub's commands |
| `skogai decisions ls` | Lists the settled project decisions |
| `mise completion zsh --tool skogai` | Prints the zsh completion script |

With mise activated, `skogai <Tab>` completes without extra setup.

## What is in the repo

- [`PROJECT.md`](PROJECT.md): the goal, scope and resolved decisions
- [`AGENTS.md`](AGENTS.md): layout and conventions for coding agents
- `.skogai/config/`: tool config, including the main mise config
- `.skogai/docs/`: docs and research notes
- `.skogai/src/`: larger components, as git submodules

The CLI itself is written in Rust and lives in [skogai/cli](https://github.com/skogai/cli).

## Contributing

Read [`PROJECT.md`](PROJECT.md) for the goal and [`AGENTS.md`](AGENTS.md) for the conventions before you change anything. Run `skogai decisions ls` before you propose an alternative to something already settled.

Changes to the program itself belong in [skogai/cli](https://github.com/skogai/cli).
