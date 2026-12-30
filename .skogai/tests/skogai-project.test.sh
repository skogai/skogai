#!/usr/bin/env bash
# skogai project reads both folders, checks a file, and counts the tasks of each project.
# Run: bash .skogai/tests/skogai-project.test.sh   (needs argc, jq)
set -u

cmds=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/config/commands
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin" "$tmp/pub" "$tmp/priv"
export SKOGAI_PROJECT_DIRS=$tmp/pub:$tmp/priv
cat >"$tmp/bin/gh" <<'S'
#!/usr/bin/env bash
case $* in
*o/a/issues*) echo '[{"number":1,"title":"t","html_url":"u","labels":[{"name":"ready-for-agent"}],"assignees":[]}]' ;;
*o/b/issues*) echo '[]' ;;
*) exit 1 ;;
esac
S
chmod +x "$tmp/bin/gh"
PATH=$tmp/bin:$PATH
echo '{"about":"public a","repo":"o/x","cwd":"~/a","agent":["claude"]}' >"$tmp/pub/a.json"
echo '{"about":"private a","repo":"o/a","cwd":"~/a","agent":["claude"]}' >"$tmp/priv/a.json"
echo '{"repo":"o/b","cwd":"/b","agent":["claude"]}' >"$tmp/priv/b.json"

fail=0
# check <what> <expected exit> <pattern for the output> <arguments...>
check() {
  local what=$1 want=$2 pat=$3 rc=0
  shift 3
  "$cmds/skogai-project" "$@" >"$tmp/out" 2>&1 || rc=$?
  if [[ $rc == "$want" ]] && grep -qE -- "$pat" "$tmp/out"; then echo "ok   $what"; else
    echo "FAIL $what: exit $rc, got: $(cat "$tmp/out")"
    fail=1
  fi
}
check "ls counts the tasks" 0 '^a +o/a +0 triage, 1 ready, 0 working, 0 for you +private a' ls
check "ls has a project without tasks" 0 '^b +o/b +0 triage, 0 ready' ls
check "show expands the folder, private wins" 0 "\"about\":\"private a\",\"repo\":\"o/a\",\"cwd\":\"$HOME/a\"" show a
check "an unknown project is a usage error" 2 'a' show nope
echo '{"repo":"o/gone","cwd":"/c","agent":["claude"]}' >"$tmp/pub/c.json"
check "a repo that cannot be read gives exit 1" 1 'issues of c' ls
check "and the others are still listed" 1 '^a +o/a +0 triage, 1 ready' ls
echo '{"repo":"nope","cwd":"/c","agent":["claude"]}' >"$tmp/pub/c.json"
check "a bad file is refused" 1 'repo is owner/name' show c
for f in "$cmds"/../projects/*.json; do
  SKOGAI_PROJECT_DIRS=$cmds/../projects check "$(basename "$f") is valid" 0 '"repo"' show "$(basename "$f" .json)"
done
exit "$fail"
