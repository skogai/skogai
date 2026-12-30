#!/usr/bin/env bash
# up makes the missing tabs once, down closes only the file's own, and a bad file is refused.
# Run: bash .skogai/tests/skogai-workspace.test.sh   (needs argc, jq)
set -u

cmd=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/config/commands/skogai-workspace
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export SKOGAI_WORKSPACE_DIR=$tmp/ws SKOGAI_HERDR_PANES=$tmp/panes.json LOG=$tmp/log WIN=$tmp/win.json SHELL=/bin/sh
mkdir "$tmp/bin" "$tmp/ws"
# A window that keeps its state in $WIN
cat >"$tmp/bin/herdr-app" <<'S'
#!/usr/bin/env bash
[[ $1 != ls ]] || exec cat "$WIN"
echo "$2 $3" >>"$LOG"
edit() { jq --argjson a "$1" --arg t "t$RANDOM$RANDOM" "$2" "$WIN" >"$WIN.new" && mv "$WIN.new" "$WIN"; jq -c .out "$WIN"; }
tab='{id: ("tb" + $a_tab), name: $a_tab, terminals: [{terminal: $t, pane: ("p" + $a_tab), status: null}]}'
case $2 in
space.new) edit "$3" '($a.tab) as $a_tab | .spaces += [{id: "sp1", name: $a.name, machine: null, tabs: ['"$tab"']}] | .out = {space: "sp1", terminal: $t}' ;;
tab.new) edit "$3" '($a.name) as $a_tab | (.spaces[] | select(.id == $a.space) | .tabs) += ['"$tab"'] | .out = {terminal: $t}' ;;
tab.close) edit "$3" 'del(.spaces[].tabs[] | select(.id == $a.id)) | .out = {}' ;;
esac
S
cat >"$tmp/bin/hc" <<'S'
#!/usr/bin/env bash
echo "hc $*" >>"$LOG"
[[ $1 != get ]] || echo '{"address":"t1","state":"live","status":{"app":"claude-code","state":"idle"}}'
S
chmod +x "$tmp/bin/"*
PATH=$tmp/bin:$PATH
echo '{"spaces":[]}' >"$WIN"
echo '{"space":"other","panes":[{"name":"w-orchestrator","space":"w","cwd":"~","argv":["agent"]}]}' >"$SKOGAI_HERDR_PANES"
echo '{"cwd":"~/x","tabs":[{"name":"one","run":"make","split":[{"dir":"down","run":"top"}]},{"name":"two","cwd":"~/y"}]}' >"$tmp/ws/w.json"

fail=0
# check <what> <expected exit> <expected log, or a pattern for the output> <arguments...>
check() {
  local what=$1 want=$2 log=$3 rc=0
  shift 3
  : >"$LOG"
  "$cmd" "$@" >"$tmp/out" 2>&1 || rc=$?
  if [[ $rc == "$want" ]] && { [[ $(grep -v '^hc\|rename' "$LOG") == "$log" ]] || grep -q -- "$log" "$tmp/out"; }; then echo "ok   $what"; else
    echo "FAIL $what: exit $rc, got: $(cat "$LOG" "$tmp/out")"
    fail=1
  fi
}
sh='"/bin/sh","-ic"'
check "up makes the space, tabs and split" 0 "space.new {\"name\":\"w\",\"tab\":\"one\",\"folder\":\"$HOME/x\",\"focus\":false,\"argv\":[$sh,\"make; exec /bin/sh\"]}
pane.split {\"direction\":\"down\",\"argv\":[$sh,\"top; exec /bin/sh\"],\"pane\":\"pone\"}
tab.new {\"name\":\"two\",\"space\":\"sp1\",\"folder\":\"$HOME/y\",\"focus\":false}" up w
if grep -qxF 'hc get w-orchestrator' "$LOG"; then echo "ok   up starts the standing agent of the space"; else
  echo "FAIL up starts the standing agent of the space"
  fail=1
fi
check "up again makes nothing" 0 "" up w
if grep -qv '^hc\|rename' "$LOG"; then
  echo "FAIL up again touched the window"
  fail=1
fi
jq '(.spaces[0].tabs[] | select(.name == "two").terminals[0].status) = "working" | .spaces[0].tabs += [{id:"tbmine",name:"mine",terminals:[]}]' "$WIN" >"$tmp/w" && mv "$tmp/w" "$WIN"
check "down leaves a working agent and other tabs" 0 'tab.close {"id":"tbone","confirmed":true}' down w
check "down --force closes the working one" 0 'tab.close {"id":"tbtwo","confirmed":true}' down --force w
if [[ $(jq -r '.spaces[0].tabs[].name' "$WIN") == mine ]]; then echo "ok   a tab made by hand is still there"; else
  echo "FAIL a tab made by hand is still there"
  fail=1
fi

mkdir "$tmp/dir"
check "new writes a file" 0 "$tmp/ws/n.json" new n --cwd "$tmp/dir"
check "new does not overwrite" 1 "already exists" new n --cwd "$tmp/dir"
check "new refuses a bad name" 2 "bad name" new ../n --cwd "$tmp/dir"
check "an unknown workspace is refused" 2 "" up nope
echo '{"cwd":"~","tabs":[{"name":"a"},{"name":"a"}]}' >"$tmp/ws/dup.json"
check "two tabs with one name are refused" 1 "same name" up dup
echo '{"cwd":"~","tabs":[{"name":"w-orchestrator"}]}' >"$tmp/ws/agent.json"
check "a named agent as a tab is refused" 1 "is a named agent" up agent
exit "$fail"
