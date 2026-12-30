#!/usr/bin/env bash
# Rehearse the current hub integration without reading the user's Codex home.
# Run from a checkout with codex, skogai, argc, jq and yq on PATH.
# --strict also requires the rendered instructions to be portable.
set -euo pipefail
case ${1:-} in
"" | --strict) ;;
*)
  echo "usage: bash $0 [--strict]" >&2; exit 2
  ;;
esac
hub=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)
mkdir -p "$hub/tmp"
work=$(mktemp -d "$hub/tmp/codex-home.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
fixture="$work/home/skogai/config"
mkdir -p "$work/home/.codex" "$work/temp" "$work/project" "$fixture/commands"
cp -R "$hub/config/rules" "$fixture/"
cp -R "$hub/config/commands/"{rules,skogai-rules,skogai-rules.usage.kdl} "$fixture/commands/"
git init -q "$work/project"
cd "$work/project"

# Tools may be mise shims, which look for their config in the real home.
# Put the real binaries first. node is here because codex can be a node script.
tool_path=$PATH
for t in node codex skogai argc jq yq; do
  if bin=$(mise which "$t" 2>/dev/null); then tool_path=$(dirname "$bin"):$tool_path; fi
done

# Keep only tool lookup paths. HOME and TMPDIR are private sibling directories.
# The fixture explicitly models a Codex agent launched with this hub's config.
env -i PATH="$tool_path" HOME="$work/home" TMPDIR="$work/temp" \
  SKOGAI_CONFIG_DIR="$fixture" SKOGAI_AGENT=codex \
  bash -euo pipefail -s -- "${1:-}" <<'CHECK'
umask 077
skogai env --json | jq -e 'any(.entries[]; .key == "SKOGAI_AGENT" and .value == "codex")' >/dev/null
skogai help rules >/dev/null
echo "ok   agent identity and hub command discovery with explicit launcher settings"

# Encode the absolute config directory as a quoted TOML string.
config="$HOME/.codex/config.toml"
{
    echo '[shell_environment_policy]'
    echo 'inherit = "core"'
    echo '[shell_environment_policy.set]'
    echo 'SKOGAI_AGENT = "codex"'
    printf 'SKOGAI_CONFIG_DIR = %s\n' "$(jq -Rn --arg dir "$SKOGAI_CONFIG_DIR" '$dir')"
} > "$config"
cp "$config" "$TMPDIR/before.toml"
codex app-server --strict-config --print-startup-config >/dev/null
echo "ok   Codex accepts the minimal settings fixture"

instructions="$HOME/.codex/AGENTS.md"
echo 'Keep my local instructions.' > "$instructions"
skogai rules install
skogai rules check --strict >/dev/null
grep -Fxq 'Keep my local instructions.' "$instructions"
grep -Fq '<!-- skogai:rules start' "$instructions"
cp "$instructions" "$TMPDIR/first.md"
skogai rules install
cmp "$TMPDIR/first.md" "$instructions"
cmp "$TMPDIR/before.toml" "$config"
[[ ! -L $instructions && ! -L $config ]]
echo "ok   repeated rules install preserves local instructions and Codex settings"

# Ignore references into the fixture's own home, including generated rule paths.
count=$(jq -Rs --arg home "$HOME/" '
    split($home) | join("~/") | split("\n")
    | map(select(test("/(home|Users)/[^/[:space:]]+/"))) | length
' "$instructions")
if ((count)); then
    echo "WARN $count rendered lines reference another home. Review config/rules and the rules renderer." >&2
    if [[ $1 == --strict ]]; then exit 3; fi
fi
CHECK
