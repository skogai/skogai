#!/usr/bin/env bash
# skogai settings merges the hub's files into throwaway settings and keeps what is not from the hub.
# Run: bash .skogai/tests/skogai-settings.test.sh   (needs argc, jq)
set -uo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
cmd=$root/config/commands/skogai-settings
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

base=$work/config/settings/claude settings=$work/home/.claude/settings.json
mkdir -p "$base" "$work/home/.claude"
cat >"$base/base.json" <<'EOF'
{ "off": false, "dir": "$HOME/notes", "nested": { "a.b": 1, "gone": { "x": 1 } }, "theme": "dark", "list": ["a"] }
EOF
cat >"$base/here.json" <<'EOF'
{ "hooks": {
  "Stop": [ { "hooks": [ { "type": "command", "command": "$HOME/bin/here stop", "timeout": 5 } ] } ],
  "PreToolUse": [ { "matcher": "Bash", "hooks": [ { "type": "command", "command": "here", "args": ["pre"] } ] } ] } }
EOF
echo '{ "hooks": { "Stop": [ { "hooks": [ { "type": "command", "command": "missing" } ] } ] } }' >"$base/missing.json"
cat >"$base/../tools.json" <<'EOF'
{ "here": "test -e \"$HOME/here\"", "missing": "false" }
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
is "a machine's own value is yours, also the first time" "$(c check | grep -c '^claude: yours  theme: "light" here, "dark" in the hub$')" 1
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
jq '.nested = {"a.b": 2} | .list = ["c"]' "$base/base.json" >"$work/b" && cp "$work/b" "$base/base.json"
is "a changed base updates what is still its own" "$(c install --json | actions)" "yours off,set nested.a.b,yours theme,yours list,remove nested.gone.x,yours hook here PreToolUse (Bash)"
is "an emptied object goes too" "$(jq -c .nested "$settings")" '{"a.b":2}'

c install --force >/dev/null
is "--force takes the base" "$(jq -c '[.off, .theme, .list, (.hooks.PreToolUse | length)]' "$settings")" '[false,"dark",["c"],1]'
rm "$work/home/here"
c install >/dev/null
is "a tool that is gone loses its hooks" "$(jq -c .hooks "$settings")" '{"Stop":[{"hooks":[{"type":"command","command":"own"}]}]}'

is "SKOGAI_JSON prints JSON" "$(env -u CLAUDE_CONFIG_DIR HOME="$work/home" SKOGAI_CONFIG_DIR="$work/config" SKOGAI_STATE_DIR="$work/state" SKOGAI_JSON=1 PATH="$work/bin:$PATH" "$cmd" ls | jq -c '[.name, .here]' | paste -sd " ")" '["claude",true] ["opencode",false] ["cursor",false]'
printf '{ broken' >"$settings"
c install >/dev/null 2>&1
is "broken settings are refused and left alone" "$?,$(cat "$settings")" "1,{ broken"
rm "$settings"
c install >/dev/null
is "missing settings are made, private" "$(jq -r .theme "$settings"),$(stat -c %a "$settings")" "dark,600"
mv "$settings" "$work/linked.json" && ln -s "$work/linked.json" "$settings"
jq '.theme = "new"' "$base/base.json" >"$work/b" && cp "$work/b" "$base/base.json"
c install >/dev/null
is "a linked file stays a link" "$(readlink "$settings"),$(jq -r .theme "$work/linked.json")" "$work/linked.json,new"
rm -r "$work/home/.claude"
c install >/dev/null 2>&1
is "no Claude Code here is fine" "$?,$([[ -e $work/home/.claude ]] && echo made)" "0,"

# Other agents: a file whose values, not only hooks, belong to a tool.
cursor=$work/home/.cursor/mcp.json
mkdir -p "$work/home/.cursor" "$base/../cursor"
cat >"$base/../cursor/here.json" <<'EOF'
{ "mcpServers": { "here": { "command": "$HOME/bin/here" } } }
EOF
echo '{ "mcpServers": { "own": { "command": "own" } } }' >"$cursor"
c install cursor >/dev/null
is "a tool that is not here adds nothing" "$(jq -c '.mcpServers | keys' "$cursor")" '["own"]'
touch "$work/home/here"
c install cursor >/dev/null
is "a tool that is here adds its values" "$(jq -c '[.mcpServers | keys, .here.command]' "$cursor")" "[[\"here\",\"own\"],\"$work/home/bin/here\"]"
rm "$work/home/here"
c install cursor >/dev/null
is "and a tool that is gone takes them along" "$(jq -c '.mcpServers | keys' "$cursor")" '["own"]'

# A test that cannot run, such as podman in a sandbox, is not a tool that is gone.
probe() { jq --arg test "$1" '.here = $test' "$base/../tools.json" >"$work/b" && cp "$work/b" "$base/../tools.json"; }
mkdir -p "$work/home/.claude"
probe true
c install >/dev/null
cp "$settings" "$work/probed.json"
probe "exit 125"
is "a test that cannot run removes nothing" "$(c install --json | actions),$(cmp "$settings" "$work/probed.json" && echo same),$(jq -c '.mcpServers | keys' "$cursor")" ',same,["here","own"]'
probe false
is "and the tool can still be found gone later" "$(c install --json | jq -r .action | sort | uniq -c | xargs)" "3 remove"
probe "exit 125"
is "nor does it add anything" "$(c install --json | actions)" ""
rm -r "$work/home/.claude" && mkdir "$work/home/.claude"
printf '{ broken' >"$cursor"
c install >/dev/null 2>&1
is "one broken file stops the others from being written" "$?,$(ls "$work/home/.claude")" "1,"
c check nope >/dev/null 2>&1
is "an unknown name is a usage error" $? 2
echo '{}' >"$base/untested.json"
c check claude >/dev/null 2>&1
is "a tool without a test is an error" $? 1

for name in claude opencode cursor; do
  SKOGAI_CONFIG_DIR=$root/config HOME=$work/home SKOGAI_STATE_DIR=$work/state2 PATH=$work/bin:$PATH "$cmd" show "$name" >/dev/null
  is "the real files of $name parse" $? 0
done

echo "$fails of $count failed"
((fails == 0))
