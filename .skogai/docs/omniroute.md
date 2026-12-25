# OmniRoute: using the remote gateway from the CLI

OmniRoute is an AI router: one endpoint that speaks the OpenAI and Anthropic APIs and passes calls on to provider accounts.
We use the instance at `https://omniroute.aldervall.se` as a client. It is not ours: its provider accounts and quota belong to its operator.

Checked on 2026-12-25 with CLI 3.8.55 against server 3.8.56. `omniroute <command> --help` has the exact flags.

## Two keys, two jobs

| fnox secret | Kind | Works on | Rejected on |
|---|---|---|---|
| `SKOGAI_OMNIROUTE_API_KEY` | Access token `oma_live_…`, scope `admin` | Management: `/api/*` | `/v1/*` (401) |
| `SKOGAI_OMNIROUTE_MODEL_KEY` | API key `sk-…`, named `skogai` on the server | Model calls: `/v1/*` | not tested on `/api/*` |

Both are age-encrypted in the global fnox config, `~/.config/fnox/config.toml`, not in this repo. A 401 "Invalid API key" on a model call usually means the access token was sent.

The model key has no expiry, spending limit or model restriction.

## Setup

The CLI is in the global mise config, `~/.config/mise/config.toml`:

```toml
"npm:omniroute" = { version = "latest", trust_policy_excludes = ["@pierre/theme@1.1.0"] }
```

The exclusion is needed because that dependency lost its npm provenance at 1.1.0. If a later version trips the same check, review it before adding it.

On a new machine, save the management connection. This prompts for a password, so nothing lands in shell history:

```sh
omniroute connect https://omniroute.aldervall.se
omniroute contexts current      # server, auth and scope in use
```

`connect --key <token>` also works, but puts the token in shell history. To use the fnox token without that:

```sh
fnox get SKOGAI_OMNIROUTE_API_KEY |
  omniroute contexts add omniroute.aldervall.se --url https://omniroute.aldervall.se --access-token-stdin --scope admin
omniroute contexts use omniroute.aldervall.se
```

(From the help text; the two commands above have not been run here.) Contexts are saved in `~/.omniroute/config.json`, mode 0600, in plain text when no OS keychain is available.

## Which key the CLI sends

1. An explicit `--api-key`
2. The active context's credential, if the request goes to that context's server
3. `OMNIROUTE_API_KEY`

So with the remote context active, setting only `OMNIROUTE_API_KEY` has no effect and model commands return 401. For model calls, step out of the context:

```sh
omni() {
  OMNIROUTE_API_KEY="$(fnox get SKOGAI_OMNIROUTE_MODEL_KEY)" \
  OMNIROUTE_CONTEXT=default \
  OMNIROUTE_BASE_URL=https://omniroute.aldervall.se \
  omniroute "$@"
}
```

The examples below use `omni` for model calls and plain `omniroute` for management. `omni` is not installed anywhere; paste it or add it to your shell config.

## Model calls

```sh
omni models --search opus                             # find a model id
omni chat -m cc/claude-haiku-5-5 --no-history "Hi"    # one-shot prompt
omni chat -m cc/claude-haiku-5-5 --file prompt.md     # or --stdin, --system, --stream
```

Without `--no-history`, `chat` saves to `~/.omniroute/cli-history.jsonl`.

The server lists 705 models. Being listed does not mean a model works; only `cc/claude-haiku-5-5` has been called.

| Prefix | Meaning |
|---|---|
| `cc/`, `claude/` | Claude; most models are listed under both |
| `agy/` | Gemini and Claude through the `agy` provider |
| `auto`, `auto/coding`, `auto/cheap`, … | OmniRoute picks the model |
| `-low` … `-max` suffix | Reasoning effort |

### From code

| API | Base URL | Tested |
|---|---|---|
| OpenAI | `https://omniroute.aldervall.se/v1` | `/models`, and `/chat/completions` through `omni chat` |
| Anthropic | `https://omniroute.aldervall.se` | `/v1/messages` |

```sh
curl -s https://omniroute.aldervall.se/v1/messages \
  -H @<(printf 'x-api-key: %s' "$(fnox get SKOGAI_OMNIROUTE_MODEL_KEY)") \
  -H 'anthropic-version: 2023-06-01' -H 'content-type: application/json' \
  -d '{"model":"cc/claude-haiku-5-5","max_tokens":64,"messages":[{"role":"user","content":"Hi"}]}'
```

In a mise task, list the secret: `secrets = ["SKOGAI_OMNIROUTE_MODEL_KEY"]`. For one command:

```sh
mise x --secrets SKOGAI_OMNIROUTE_MODEL_KEY -- <command>
```

## Coding tools

Only the dry runs have been tested. Start with `--dry-run`, which shows the plan without starting or writing anything.

```sh
# one session, no config files changed
omni run claude --remote https://omniroute.aldervall.se --api-key-env OMNIROUTE_API_KEY \
  --model cc/claude-opus-5-6 --dry-run
omni run codex  --remote https://omniroute.aldervall.se --api-key-env OMNIROUTE_API_KEY \
  --model cc/claude-opus-5-6 --dry-run

# saved Claude Code profiles in ~/.claude/profiles/<name>/
omni setup-claude --remote https://omniroute.aldervall.se --only claude-opus-5-6 --dry-run
```

- `run` removes most environment variables, including the `SKOGAI_*` and `MISE_*` ones. `--inherit-env` keeps them, but hands every credential in your environment to the tool.
- `setup-claude` writes one profile per matching model, effort variants included. Always narrow it with `--only`.
- The profiles contain no key; `ANTHROPIC_AUTH_TOKEN` has to be set when Claude Code starts.
- `omniroute launch --list` shows the other supported tools. There are also `setup-codex`, `setup-opencode`, `setup-aider` and more.

## Management

### Looking around

```sh
omniroute health
omniroute providers status      # the server's provider accounts
omniroute usage analytics       # requests and tokens per provider
omniroute usage logs --limit 20
omniroute cost
omniroute tokens list
omniroute tokens scopes         # what read, write and admin allow
omniroute api tags              # every REST group; then: omniroute api <group> --help
```

Add `--output json` before the command for JSON. A `Loaded env from …` line comes first, so strip it before `jq`:

```sh
omniroute --output json api api-keys get-api-keys 2>/dev/null | sed -n '/^{/,$p' | jq '.keys[].name'
```

### Commands that mislead in remote mode

| Command | What happens | Use instead |
|---|---|---|
| `providers list` | Says none are configured; the server has 4 | `providers status` |
| `status`, `doctor`, `config list` | Describe this machine, not the server | `health` |
| `cache status` | 401 with the access token | none found |
| `compression status` | 403, only allowed from the server itself | none |
| `keys add` | Adds a *provider's* key, not an OmniRoute API key | `api api-keys post-api-keys` |
| `omniroute` with no command | Starts a local server | `omniroute --help` |

### Changing things

The token is `admin` on someone else's server. Agents: ask before any command that changes it, such as `providers add/edit/remove`, `combo create/switch`, `policy`, or `post-`, `put-`, `patch-` and `delete-` commands under `api`.

Create an API key. The response contains the key, so send it to fnox instead of the screen. The server has key reveal switched off, so it can't be shown again:

```sh
# --global: without it, fnox set writes to the fnox.toml in the current directory
omniroute --output json api api-keys post-api-keys --body '{"name":"my-key"}' 2>/dev/null |
  sed -n '/^{/,$p' | jq -r .key | fnox set --global MY_KEY -p age
```

Replace the `skogai` model key. The old value stops working at once:

```sh
ID=$(omniroute --output json api api-keys get-api-keys 2>/dev/null |
  sed -n '/^{/,$p' | jq -r '.keys[] | select(.name == "skogai") | .id')
omniroute --output json api keys post-api-keys-id-regenerate --id "$ID" 2>/dev/null |
  sed -n '/^{/,$p' | jq -r .key | fnox set --global SKOGAI_OMNIROUTE_MODEL_KEY
```

Replace the access token: the server refuses to create `admin` tokens remotely ("can only be created from the dashboard or the
local CLI"). Create it in the dashboard, or have the operator do it, then:

```sh
fnox set --global SKOGAI_OMNIROUTE_API_KEY         # paste the new token at the hidden prompt
omniroute tokens list                     # note the old token's id
# switch the saved connection to the new token (see Setup) and check it before revoking
omniroute tokens revoke <old-id>
```

Weaker tokens for daily use (from the help text, not run here):

```sh
omniroute tokens create --name skogai-read --scope read --expires 90   # prints the token
```

## Environment variables

| Variable | Purpose |
|---|---|
| `OMNIROUTE_BASE_URL` | Server URL; overrides the context's |
| `OMNIROUTE_API_KEY` | Key used when no context credential applies |
| `OMNIROUTE_CONTEXT` | Context for this command |
| `OMNIROUTE_LANG` | Display language |

The matching flags are `--base-url`, `--api-key`, `--context` and `--lang`.

## Not set up on the server

As of 2026-12-25 there are no combos (named routing and fallback chains), so `omniroute simulate` with the default model finds nothing to route.
