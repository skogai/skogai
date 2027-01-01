# Fresh-machine setup

From zero to a working hub. Each step says what to do, why it is needed, and a
command that proves it worked. This doc is the spec for `skogai doctor`: each
proof below becomes one doctor check (issue in brackets).

Steps marked **(guess)** have not been run on a fresh machine yet; issue #13
(clean podman container) is where they get confirmed or corrected.

## 1. Install mise

```sh
curl https://mise.run | sh
export PATH="$HOME/.local/bin:$PATH"   # where mise.run puts mise; step 8 makes it permanent
```

**Why:** mise installs every other tool, runs the tasks and injects secrets. The
hub config sets `min_version = "2026.10.4"` because older mise rejects
`secrets = [...]` on a task.

**Proof** [#9]:

```sh
mise --version          # >= 2026.10.4
```

## 2. Clone the hub

```sh
git clone https://github.com/skogai/skogai ~/skogai
cd ~/skogai
```

**Why:** the hub holds the mise config, the secret ciphertext and the
submodules. Paths in the docs assume `~/skogai` (`$SKOGAI`).

**Proof:**

```sh
git -C ~/skogai rev-parse --show-toplevel
```

## 3. Point mise at the hub config

```sh
mkdir -p ~/.config/environment.d
echo 'MISE_DEFAULT_CONFIG_FILENAME=.skogai/config/mise.toml' \
  > ~/.config/environment.d/50-skogai-mise.conf
```

**Why:** mise only reads `.skogai/config/mise.toml` when this variable is set
*before* mise starts. The same line in the root `mise.toml` `[env]` reaches only
child processes. Without it mise silently ignores the hub's tools, tasks and
secrets, and nothing errors.

**Proof:** after step 4.

## 4. Log out and back in

**Why:** `environment.d` is read by the systemd user manager at login, so the
variable from step 3 does not exist in shells opened before that.

**Proof** [#8]:

```sh
printenv MISE_DEFAULT_CONFIG_FILENAME   # .skogai/config/mise.toml
mise config ls                          # lists ~/skogai/.skogai/config/mise.toml
```

**(guess)** `environment.d` only reaches sessions started through systemd
(graphical login, `systemd --user` services). A plain ssh or tty login, or a
container without systemd (#13), may not get it; there the fallback is
`export MISE_DEFAULT_CONFIG_FILENAME=.skogai/config/mise.toml` in `~/.zshenv`.

## 5. Trust and install the tools

```sh
cd ~/skogai
mise trust          # (guess) needed once for a config outside mise's trusted paths
mise install
mise use -g argc jq yq usage  # the hub's commands need these; its mise config does not declare them
```

**Why:** installs everything in `[tools]`: the `skogai` program through the
`packslip:` backend (with its completions and man page) and `fnox` for secrets.

**Proof** [#9]:

```sh
mise ls --current --json   # every [tools] entry has "installed": true
mise exec -- skogai --help # not on PATH until step 8 activates mise
skogai --help
```

## 6. Initialise the submodules

```sh
mise deps                                  # experimental; git-submodule auto-inits
# or: git submodule update --init --recursive
```

**Why:** `.skogai/src/{mise,cli,cloudflare,agentmail}` are submodules. A missing
one breaks any task that reads its sources. `[deps] git-submodule = { auto =
true }` should init them on its own **(guess: when exactly `auto` fires)**, so
this step may be a no-op.

**Proof** [#10]:

```sh
git submodule status | grep '^-'   # prints nothing
```

## 7. Put the fnox age key in place

The private key is not in git or dotfiles. Either copy it from a machine that
has it:

```sh
mkdir -p ~/.config/fnox
scp <other-machine>:.config/fnox/age.txt ~/.config/fnox/age.txt
chmod 600 ~/.config/fnox/age.txt
```

or, for a new machine that should get its own key **(guess: exact re-encrypt
command not checked)**: generate one with `age-keygen -o ~/.config/fnox/age.txt`,
add its public key to `recipients` in `fnox.toml`, and re-encrypt the secrets
from a machine that can already decrypt them.

**Why:** `fnox.toml` holds only ciphertext. Without the key every task that
lists `secrets` fails (`if_missing = "error"` makes it fail closed rather than
run with an empty value).

**Proof** [#11] (never prints values):

```sh
stat -c %a ~/.config/fnox/age.txt   # 600
mise exec -- fnox check            # exits 0 when every required secret decrypts
```

## 8. Activate mise in the shell

```sh
echo 'eval "$(mise activate zsh)"' >> ~/.zshrc
exec zsh
```

**Why:** completions and the hub's `[env]` only reach shells where mise is
active. Claude Code gets the same through the `SessionStart` hook in
`.claude/settings.json`, which needs no manual step.

**Proof** [#12]:

```sh
mise doctor | grep -i activated       # (guess: exact wording of mise doctor output)
mise completion zsh --tool skogai     # prints a completion script
```

## 9. Check everything at once

```sh
skogai doctor --strict   # exits 0 (not built yet: #8–#12)
```

## Optional

- **Bitwarden secrets:** `export BW_SESSION="$(bw unlock --raw)"` in the shell
  that runs mise. Only needed for secrets with `provider = "bitwarden"`. See
  `research/fnox-secrets.md`.
- **Agent identity:** `SKOGAI_AGENT = { default = "skogix" }` in the global mise config
  `[env]`. It has to be a default: a plain value replaces the name an agent starts with, such as
  Claude Code's `claude` from `config/settings/claude/base.json` (decision `agent-mail-identity`). Not needed for bootstrap.

## Open questions

- Where is `$SKOGAI` set? Nothing in the hub config defines it yet.
- Should `MISE_DEFAULT_CONFIG_FILENAME` move to `~/.zshenv` as the default, since
  it also covers ssh logins and containers?
- Prerequisites assumed but not listed: `git`, `curl`, `zsh`, `age-keygen` for
  a new key.
