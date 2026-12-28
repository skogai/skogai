#!/usr/bin/env bash
# skogai claude merges a base into a throwaway settings.json and keeps what is not from the base.
# Run: bash .skogai/tests/skogai-claude.test.sh   (needs argc, jq)
set -uo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
cmd=$root/config/commands/skogai-claude
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fails=0 count=0
is() { # is <what> <got> <want>
  count=$((count + 1))
  if [[ $2 == "$3" ]]; then echo "ok   $1"; else
    echo "FAIL $1: got '$2', want '$3'"
    fails=$((fails + 1))
  fi
}
# Tools may be mise shims, which look for their config in the real home.
mkdir "$work/bin"
for t in argc jq; do ln -s "$(mise which "$t" 2>/dev/null || command -v "$t")" "$work/bin/$t"; done
c() { env -u SKOGAI_JSON -u CLAUDE_CONFIG_DIR HOME="$work/home" SKOGAI_CONFIG_DIR="$work/config" SKOGAI_STATE_DIR="$work/state" PATH="$work/bin:$PATH" "$cmd" "$@"; }
actions() { jq -r '"\(.action) \(.what)"' | paste -sd ,; }

base=$work/config/claude settings=$work/home/.claude/settings.json
mkdir -p "$base" "$work/home/.claude"
cat >"$base/settings.json" <<'EOF'
{ "off": false, "dir": "$HOME/notes", "nested": { "a.b": 1, "gone": { "x": 1 } }, "theme": "dark", "list": ["a"] }
EOF
cat >"$base/hooks.json" <<'EOF'
[
  { "tool": "here", "if": "test -e \"$HOME/here\"", "hooks": [
    { "event": "Stop", "hook": { "type": "command", "command": "$HOME/bin/here stop", "timeout": 5 } },
    { "event": "PreToolUse", "matcher": "Bash", "hook": { "type": "command", "command": "here", "args": ["pre"] } } ] },
  { "tool": "missing", "if": "false", "hooks": [
    { "event": "Stop", "hook": { "type": "command", "command": "missing" } } ] }
]
EOF
cat >"$settings" <<'EOF'
{ "mine": { "keep": null }, "theme": "light",
  "permissions": { "allow": ["Bash(ls)"] },
  "hooks": { "Stop": [ { "hooks": [ { "type": "command", "command": "missing" }, { "type": "command", "command": "own" } ] } ] } }
EOF
chmod 600 "$settings"
touch "$work/home/here"
cp "$settings" "$work/first.json"

c check --strict >/dev/null
is "check --strict exits 3 before install" $? 3
is "a machine's own value is yours, also the first time" "$(c check | grep -c '^yours  theme: "light" here, "dark" in the base$')" 1
c install --dry-run >/dev/null
is "dry run writes nothing" "$(cmp "$settings" "$work/first.json" && [[ ! -e $work/state ]] && echo same)" same

c install >/dev/null
is "install exits 0" $? 0
is "values from the base, false included, \$HOME filled in" "$(jq -c '[.off, .dir, .nested["a.b"], .list]' "$settings")" "[false,\"$work/home/notes\",1,[\"a\"]]"
is "everything else is kept" "$(jq -c '[.mine, .theme, .permissions]' "$settings")" '[{"keep":null},"light",{"allow":["Bash(ls)"]}]'
is "hooks: added when the tool is here, removed when not, others kept" "$(jq -c '[.hooks.Stop[].hooks[].command], .hooks.PreToolUse' "$settings" | paste -sd ' ')" \
  "[\"own\",\"$work/home/bin/here stop\"] [{\"matcher\":\"Bash\",\"hooks\":[{\"type\":\"command\",\"command\":\"here\",\"args\":[\"pre\"]}]}]"
is "the file mode is kept" "$(stat -c %a "$settings")" 600
is "the old settings are saved" "$(cmp "$work/state/claude-settings.json.before" "$work/first.json" && echo same)" same
c check --strict >/dev/null
is "check --strict passes after install" $? 0
cp "$settings" "$work/second.json"
c install >/dev/null
is "install again changes nothing" "$(cmp "$settings" "$work/second.json" && echo same)" same

# The person changes a value, removes one, removes a hook; a tool changes its own timeout.
jq '.list = ["b"] | del(.off) | del(.hooks.PreToolUse) | (.hooks.Stop[].hooks[] | select(.timeout) | .timeout) = 60' "$settings" >"$work/edit.json"
cp "$work/edit.json" "$settings"
is "changes made here are yours" "$(c check --json | actions)" "yours off,yours theme,yours list,yours hook here PreToolUse (Bash)"
c install >/dev/null
is "and stay after install" "$(cmp "$settings" "$work/edit.json" && echo same)" same

# The base changes one value, drops a subtree and takes on a new value for one that is yours.
jq '.nested = {"a.b": 2} | .list = ["c"]' "$base/settings.json" >"$work/b" && cp "$work/b" "$base/settings.json"
is "a changed base updates what is still its own" "$(c install --json | actions)" "yours off,set nested.a.b,yours theme,yours list,remove nested.gone.x,yours hook here PreToolUse (Bash)"
is "an emptied object goes too" "$(jq -c .nested "$settings")" '{"a.b":2}'

c install --force >/dev/null
is "--force takes the base" "$(jq -c '[.off, .theme, .list, (.hooks.PreToolUse | length)]' "$settings")" '[false,"dark",["c"],1]'
rm "$work/home/here"
c install >/dev/null
is "a tool that is gone loses its hooks" "$(jq -c .hooks "$settings")" '{"Stop":[{"hooks":[{"type":"command","command":"own"}]}]}'

is "SKOGAI_JSON prints JSON" "$(env -u CLAUDE_CONFIG_DIR HOME="$work/home" SKOGAI_CONFIG_DIR="$base/.." SKOGAI_STATE_DIR="$work/state" SKOGAI_JSON=1 PATH="$work/bin:$PATH" "$cmd" check | wc -l)" 0
printf '{ broken' >"$settings"
c install >/dev/null 2>&1
is "broken settings are refused and left alone" "$?,$(cat "$settings")" "1,{ broken"
rm "$settings"
c install >/dev/null
is "missing settings are made, private" "$(jq -r .theme "$settings"),$(stat -c %a "$settings")" "dark,600"
mv "$settings" "$work/linked.json" && ln -s "$work/linked.json" "$settings"
jq '.theme = "new"' "$base/settings.json" >"$work/b" && cp "$work/b" "$base/settings.json"
c install >/dev/null
is "a linked file stays a link" "$(readlink "$settings"),$(jq -r .theme "$work/linked.json")" "$work/linked.json,new"
rm -r "$work/home/.claude"
c install >/dev/null 2>&1
is "no Claude Code here is fine" "$?,$(ls "$work/home")" "0,"

SKOGAI_CONFIG_DIR=$root/config HOME=$work/home SKOGAI_STATE_DIR=$work/state2 PATH=$work/bin:$PATH "$cmd" show >/dev/null
is "the real base parses" $? 0

echo "$fails of $count failed"
((fails == 0))
