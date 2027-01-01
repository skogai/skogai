---
name: run-skogai
description: Run, smoke-test and drive this hub's `skogai` commands in a throwaway home. Use when asked to run or start skogai, try a change to a module in config/commands, rules or settings, run the module tests, or confirm a change works in the real CLI without touching the real home.
---

The hub is a CLI: the `skogai` binary (released from skogai/cli) runs the argc scripts in
`config/commands/`. Drive it with `driver.sh`, which runs this checkout's commands against a
sandbox home, because `rules install` and `settings install` otherwise rewrite the real agents'
config. Paths are relative to the repo root. There is no build step.

## Setup

On skogix's machines everything is already on PATH. In a fresh clone, with mise 2026.10.4 or newer:

```sh
export MISE_DEFAULT_CONFIG_FILENAME=.skogai/config/mise.toml  # where this repo keeps its mise config
export MISE_TRUSTED_CONFIG_PATHS=$PWD                         # trust this clone's mise files
mise install
mise use -g argc jq yq usage                                   # the hub's mise config does not declare them
git submodule update --init .skogai/src/herdr                 # only skogai-herdr.test.sh needs it
mise x packslip:github.com/skogai/cli argc jq yq usage -- .claude/skills/run-skogai/driver.sh smoke
```

The hub's mise config does not declare `argc`, `jq`, `yq` or `usage`, so prefix each driver call
with that `mise x ... --` when they are not installed machine-wide. It names the CLI too, because
`mise x` with a tool list does not install the other tools in the config.
.claude/skills/run-skogai/driver.sh smoke
```

`-g` writes to `~/.config/mise/config.toml`. To leave that file alone, skip the line and prefix each
driver call with `mise x argc jq yq usage --`.
git submodule update --init .skogai/src/herdr                 # only skogai-herdr.test.sh needs it
mise x argc jq yq usage -- .claude/skills/run-skogai/driver.sh smoke
```

The hub's mise config does not declare `argc`, `jq`, `yq` or `usage`, so prefix each driver call
with that `mise x ... --` when they are not installed machine-wide.

## Run (agent path)

```sh
.claude/skills/run-skogai/driver.sh smoke                    # about 6 s; ends with "0 failed"
.claude/skills/run-skogai/driver.sh run rules install        # one command, same sandbox
.claude/skills/run-skogai/driver.sh run settings check
.claude/skills/run-skogai/driver.sh run decisions new use-c --decider sandbox
.claude/skills/run-skogai/driver.sh test                     # every module test in parallel, about 15 s
.claude/skills/run-skogai/driver.sh test rules settings      # only these
.claude/skills/run-skogai/driver.sh reset                    # empty the sandbox
```

`smoke` resets first and leaves its result to look at in `tmp/run-skogai/`: `home/` (what the
agents would get), `state/`, and `repo/` (an empty git repo, the working directory, where decisions
are written). `run` keeps that state between calls and passes the exit code on.

`run` refuses `herdr`, `workspace`, `task`, `mail`, `fj`, `gaming`, `repos`, `atuin`, `module` and
`update` with exit 2: they reach live services or write in this checkout, which a fake home does not
stop. Use `driver.sh test <name>`, which stubs those.

After changing a module's comments or options, also run:

```sh
SKOGAI=$PWD SKOGAI_CONFIG_DIR=$PWD/config skogai module check
```

It must name modules, either in findings or after `no findings:`. An empty `no findings:` means it
found no hub and checked nothing, and it still exits 0. `hc is not on PATH` is a harmless warning
on a machine without herdr-core.

## Gotchas

- **`unknown command 'rules'` in a fresh clone**: skogai finds the hub through `SKOGAI` and
  `SKOGAI_CONFIG_DIR`, not the working directory. Without them it silently lists only built-ins. The
  driver sets both; they also decide which checkout you test, so in a worktree a plain
  `skogai rules` still runs the main checkout.
- **mise shims break under a fake `HOME`**, since they look for their config there. The driver links
  the real binaries into the sandbox.
- **Changing only `HOME` is not isolation**: `CLAUDE_CONFIG_DIR`, `CODEX_HOME` and `XDG_*` point back
  at the real one. The driver starts from `env -i`.
- **A clone anywhere below a home with its own mise config is not a clean test**: mise reads the
  parent directories and installs that whole toolset. Clone outside it.

## Troubleshooting

- **`driver: argc not found`**: use the `mise x packslip:github.com/skogai/cli argc jq yq usage --` prefix from Setup.
- **`driver: argc not found`**: run `mise use -g argc jq yq usage`.
- **`mise use -g` ends with `sudo requires a password` or `failed to rebuild system shims`**: the
  machine's `/etc/mise` already has `jq` and `yq`. The tools work anyway; go on.
- **`driver: argc not found`**: use the `mise x argc jq yq usage --` prefix from Setup.
- **`skogai-herdr.test.sh` fails with `hc got:` and nothing after it**: the herdr submodule is not
  checked out; see Setup.
