#!/usr/bin/env bash
# Tests for config/commands/skogai-decisions. Run: bash .skogai/tests/skogai-decisions.test.sh
# Each test gets a throwaway git repo; nothing outside it is written.
set -uo pipefail

hub=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
cmd=$hub/config/commands/skogai-decisions
fails=0
count=0

ok() {
  count=$((count + 1))
  echo "ok   $1"
}
bad() {
  count=$((count + 1))
  fails=$((fails + 1))
  echo "FAIL $1${2:+: $2}"
}
expect() {
  local name=$1; shift
  if "$@"; then ok "$name"; else bad "$name"; fi
}

tmps=()
trap 'rm -rf "${tmps[@]}"' EXIT
fresh() {
  repo=$(mktemp -d)
  tmps+=("$repo")
  git -C "$repo" init -q
  cd "$repo" || exit 1
  # Only the base layer: no system layer, the hub's config layer.
  export SKOGAI_LOCAL_DIR=$repo/.skogai SKOGAI_CONFIG_DIR=$hub/config SKOGAI_SYSTEM_DIR=$repo/no-system
  unset SKOGAI_JSON SKOGAI_AGENT
}
d() { "$cmd" "$@"; }
recs() { echo "$repo/.skogai/knowledge/decisions"; }

# --- new, ls, supersede, check: the happy path
fresh
d new use-mise-from-local-bin --status accepted --decider skogix --concern mise --date 2026-11-11 >/dev/null
d new install-mise-from-pacman --status accepted --decider skogix --concern mise --date 2026-12-06 >/dev/null
expect "new writes the file" test -f "$(recs)/install-mise-from-pacman.md"
expect "new: title from the name" grep -qx '# Install mise from pacman' "$(recs)/install-mise-from-pacman.md"
expect "new: flow lists, unquoted" grep -qx 'deciders: \[skogix\]' "$(recs)/install-mise-from-pacman.md"
d supersede use-mise-from-local-bin install-mise-from-pacman >/dev/null
expect "supersede: old is superseded" grep -qx 'status: superseded' "$(recs)/use-mise-from-local-bin.md"
expect "supersede: old links to new" grep -qx 'superseded_by: \[install-mise-from-pacman\]' "$(recs)/use-mise-from-local-bin.md"
expect "supersede: new links to old" grep -qx 'supersedes: \[use-mise-from-local-bin\]' "$(recs)/install-mise-from-pacman.md"
expect "supersede: body kept" grep -qx '## Consequences' "$(recs)/use-mise-from-local-bin.md"
d supersede use-mise-from-local-bin install-mise-from-pacman >/dev/null
expect "supersede is idempotent" grep -qx 'supersedes: \[use-mise-from-local-bin\]' "$(recs)/install-mise-from-pacman.md"
out=$(d check 2>/dev/null)
rc=$?
expect "check: all ok, exit 0" test "$rc" = 0 -a "$(grep -c '^ok' <<<"$out")" = 2
expect "ls: sorted by date" test "$(d ls | awk '{print $3}' | tr '\n' ' ')" = "use-mise-from-local-bin install-mise-from-pacman "
expect "ls --status" test "$(d ls --status accepted | wc -l)" = 1
expect "ls --json is JSONL" test "$(d ls --json | jq -s 'length')" = 2
expect "SKOGAI_JSON=true means JSON" test "$(SKOGAI_JSON=true d ls | jq -s '.[0].status' -r)" = superseded
expect "new --json names the record" test "$(d new json-one --decider x --json | jq -r .created)" = json-one
expect "supersede --json names both" test "$(d supersede json-one install-mise-from-pacman --json | jq -c '[.superseded, .by]')" = '["json-one","install-mise-from-pacman"]'

# --- check finds problems, exit 0 unless --strict
fresh
d new a-decision --decider x >/dev/null
printf '# no frontmatter\n' >"$(recs)/plain.md"
printf -- '---\ntype: decision\nstatus: maybe\ndate: 12/06\ndeciders: [x]\nsupersedes: [ghost]\n---\n# bad\n' >"$(recs)/bad.md"
printf -- '---\ntype: decision\nstatus: superseded\ndate: 2026-01-01\ndeciders: [x]\n---\n# lonely\n' >"$(recs)/lonely.md"
printf -- '---\ntype: router\n---\n' >"$(recs)/SKOGAI.md"
out=$(d check 2>/dev/null)
rc=$?
expect "check: exit 0 with failures" test "$rc" = 0
expect "check: no frontmatter" grep -q 'FAIL plain: no frontmatter' <<<"$out"
expect "check: bad status" grep -q 'FAIL bad: status maybe' <<<"$out"
expect "check: bad date" grep -q 'FAIL bad: date 12/06' <<<"$out"
expect "check: dangling supersedes" grep -q 'FAIL bad: supersedes ghost, which does not exist' <<<"$out"
expect "check: superseded without link" grep -q 'FAIL lonely: status superseded without superseded_by' <<<"$out"
if grep -q SKOGAI <<<"$out"; then bad "check: router pages skipped"; else ok "check: router pages skipped"; fi
d check --strict >/dev/null 2>&1
rc=$?
expect "check --strict exits 3" test "$rc" = 3
expect "check --json" test "$(d check --json | jq -s 'map(select(.ok | not)) | length')" = 3

# --- one-sided links are caught
fresh
d new old-one --decider x >/dev/null
d new new-one --decider x >/dev/null
sed -i 's/^supersedes: \[\]/supersedes: [old-one]/' "$(recs)/new-one.md"
expect "check: one-sided supersedes" grep -q 'supersedes old-one, but old-one is not superseded_by new-one' <<<"$(d check 2>/dev/null)"

# --- usage errors exit 2, nothing written
fresh
d new Not_Kebab >/dev/null 2>&1
expect "new: bad name exits 2" test $? = 2
d new x-y --status maybe >/dev/null 2>&1
expect "new: bad status exits 2" test $? = 2
d new x-y --date tomorrow >/dev/null 2>&1
expect "new: bad date exits 2" test $? = 2
d new x-y --decider a >/dev/null
d new x-y >/dev/null 2>&1
expect "new: existing file exits 2" test $? = 2
d supersede x-y ghost >/dev/null 2>&1
expect "supersede: missing decision exits 2" test $? = 2
d frobnicate >/dev/null 2>&1
expect "unknown command exits 2" test $? = 2
d >/dev/null 2>&1
expect "no command exits 2" test $? = 2

# --- --dry-run writes nothing
fresh
out=$(d new dry-one --decider x --dry-run)
expect "new --dry-run prints the record" grep -qx 'type: decision' <<<"$out"
expect "new --dry-run writes nothing" test ! -e "$(recs)/dry-one.md"
d new a-one --decider x >/dev/null
d new b-one --decider x >/dev/null
before=$(cat "$(recs)"/*.md)
d supersede a-one b-one --dry-run >/dev/null
expect "supersede --dry-run writes nothing" test "$before" = "$(cat "$(recs)"/*.md)"

# --- defaults: decider from SKOGAI_AGENT, status from config
fresh
SKOGAI_AGENT=claude d new by-agent >/dev/null
expect "decider defaults to SKOGAI_AGENT" grep -qx 'deciders: \[claude\]' "$(recs)/by-agent.md"
expect "status defaults to proposed" grep -qx 'status: proposed' "$(recs)/by-agent.md"

# --- a repo overrides keys and the template locally
fresh
mkdir -p .skogai/decisions
printf 'dir = "../decisions"\nstatuses = ["open", "done"]\ndefault_status = "open"\npermalink_prefix = "test/decisions"\n' >.skogai/decisions/config.toml
printf -- '---\ntype: decision\nstatus: {{status}}\ndate: {{date}}\ndeciders: {{deciders}}\nconcerns: {{concerns}}\n---\n\n# {{title}}\n\nlocal template\n' >.skogai/decisions/template.md
d new local-one --decider x >/dev/null
expect "override: dir" test -f "$repo/decisions/local-one.md"
expect "override: default_status" grep -qx 'status: open' "$repo/decisions/local-one.md"
expect "override: template" grep -qx 'local template' "$repo/decisions/local-one.md"
expect "override: permalink" grep -qx 'permalink: test/decisions/local-one' "$repo/decisions/local-one.md"
expect "override: base keys kept" test "$(d config --json | jq -c .required)" = '["type","status","date","deciders"]'
expect "override: layers nearest first" test "$(d config --json | jq -r '.layers[0]')" = "$repo/.skogai/decisions"
d new other --status accepted --decider x >/dev/null 2>&1
expect "override: statuses replace the base" test $? = 2

# --- a whole local command shadows the base (skogai's own lookup)
if command -v skogai >/dev/null; then
  fresh
  mkdir -p .skogai/commands
  printf '#!/usr/bin/env bash\necho local-override\n' >.skogai/commands/skogai-decisions
  chmod +x .skogai/commands/skogai-decisions
  expect "skogai: local command wins" test "$(env -u SKOGAI_LOCAL_DIR SKOGAI_CONFIG_DIR="$hub/config" skogai decisions)" = local-override
  rm -rf .skogai/commands
  expect "skogai: base found from config layer" test "$(env -u SKOGAI_LOCAL_DIR SKOGAI_CONFIG_DIR="$hub/config" skogai decisions config --json | jq -r '.layers[-1]')" = "$hub/config/decisions"
fi

echo "$fails of $count failed"
[ "$fails" = 0 ]
