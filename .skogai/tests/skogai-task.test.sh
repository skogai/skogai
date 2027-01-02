#!/usr/bin/env bash
# A task goes from new to start to report on a pretend GitHub, in a real git worktree.
# Run: bash .skogai/tests/skogai-task.test.sh   (needs argc, jq, git)
set -u

cmd=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/config/commands/skogai-task
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin" "$tmp/p" "$tmp/live"
export SKOGAI_PROJECT_DIRS=$tmp/p DB=$tmp/db.json LOG=$tmp/log LIVE=$tmp/live GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
# GitHub with one repo, kept in $DB: {labels, issues}
cat >"$tmp/bin/gh" <<'S'
#!/usr/bin/env bash
shift
method=GET path='' input='' q=. body='{}' silent=''
while (($#)); do
  case $1 in
  -X) method=$2 && shift ;;
  --input) input=$(cat) && shift ;;
  --jq) q=$2 && shift ;;
  -f)
    k=${2%%=*} v=${2#*=}
    if [[ $k == *'[]' ]]; then body=$(jq -c --arg k "${k%??}" --arg v "$v" '.[$k] += [$v]' <<<"$body"); else body=$(jq -c --arg k "$k" --arg v "$v" '.[$k] = $v' <<<"$body"); fi
    shift
    ;;
  --silent) silent=1 ;;
  --paginate) ;;
  *) path=${1%%\?*} ;;
  esac
  shift
done
[[ -z $input ]] || body=$input
[[ $method != GET || ($body == '{}') ]] || method=POST
echo "$method $path" >>"$LOG"
edit() { jq --argjson b "$body" --argjson n "${n:-0}" "$1" "$DB" >"$DB.new" && mv "$DB.new" "$DB"; }
out() { [[ $silent ]] || jq -r "$q" <<<"$1"; }
n=$(grep -oE 'issues/[0-9]+' <<<"$path" | grep -oE '[0-9]+')
case "$method $path" in
"GET user") out '{"login":"me"}' ;;
"GET repos/o/r") out '{"default_branch":"main"}' ;;
"GET repos/o/r/labels") out "$(jq -c .labels "$DB")" ;;
"POST repos/o/r/labels") edit '.labels += [$b]' ;;
"GET repos/o/r/issues") out "$(jq -c .issues "$DB")" ;;
"POST repos/o/r/issues") edit '.issues += [$b + {number: (.issues | length + 1), html_url: "u", state: "open", user: {login: "me"}, assignees: [], labels: [$b.labels[] | {name: .}]}]' && out "$(jq -c '.issues[-1]' "$DB")" ;;
"GET repos/o/r/issues/"*/comments) out "$(jq -c --argjson n "$n" '[.issues[] | select(.number == $n and .comment) | {user: {login: "me"}, created_at: "now", body: .comment}]' "$DB")" ;;
"GET repos/o/r/issues/"*) out "$(jq -ce --argjson n "$n" '.issues[] | select(.number == $n)' "$DB")" ;;
"POST repos/o/r/issues/"*/assignees) edit '(.issues[] | select(.number == $n)).assignees = [$b.assignees[] | {login: .}]' ;;
"DELETE repos/o/r/issues/"*/assignees) edit '(.issues[] | select(.number == $n)).assignees = []' ;;
"POST repos/o/r/issues/"*/comments) edit '(.issues[] | select(.number == $n)).comment = $b.body' && out '{"html_url":"u#c"}' ;;
"PATCH repos/o/r/issues/"*) edit '(.issues[] | select(.number == $n)) |= (.assignees = $b.assignees | .labels = [$b.labels[] | {name: .}])' ;;
*) exit 1 ;;
esac
S
cat >"$tmp/bin/hc" <<'S'
#!/usr/bin/env bash
printf 'hc %s\n' "$*" >>"$LOG"
case $1 in
ls) echo "{\"terminals\":[{\"address\":\"t9\",\"name\":\"other\"}${HC_REMOTE:+,{\"address\":\"far/t4\",\"name\":\"skogai-orchestrator\"\}}]}" ;;
send) [[ -z ${HC_SEND_FAIL:-} ]] ;;
get) [[ -e "$LIVE/$2" ]] && echo "{\"state\":\"live\",\"status\":{\"state\":\"${HC_STATE:-working}\",\"message\":\"trust this folder\"}}" ;;
run)
  [[ -z ${HC_FAIL:-} ]] || exit 1
  while [[ $1 != --name ]]; do shift; done
  touch "$LIVE/$2"
  echo "{\"address\":\"t1\",\"first_message\":{\"sent\":${HC_SENT:-true}}}"
  ;;
esac
S
chmod +x "$tmp/bin/"*
PATH=$tmp/bin:$PATH
echo '{"labels":[{"name":"ready-for-human"}],"issues":[]}' >"$DB"
g() { git -c user.name=t -c user.email=t@t -c init.defaultBranch=main "$@"; }
g init -q "$tmp/up" && g -C "$tmp/up" commit -q --allow-empty -m one && g clone -q "$tmp/up" "$tmp/co"
jq -n --arg cwd "$tmp/co" '{repo: "o/r", cwd: $cwd, agent: ["claude", "-x"]}' >"$tmp/p/pr.json"

unset SKOGAI_JSON SKOGAI_TASK_AUTHORS SKOGAI_TASK_WORKERS SKOGAI_TASK_REPORT_TO
fail=0
ok() { # ok <what> <command...>
  local what=$1
  shift
  if "$@"; then echo "ok   $what"; else
    echo "FAIL $what: $(cat "$tmp/out")"
    fail=1
  fi
}
# check <what> <expected exit> <pattern for the output> <arguments...>
check() {
  local what=$1 want=$2 pat=$3 rc=0
  shift 3
  : >"$LOG"
  "$cmd" "$@" >"$tmp/out" 2>&1 || rc=$?
  ok "$what (exit $rc)" matches "$rc" "$want" "$pat"
}
# shellcheck disable=SC2329 # run through ok
matches() { [[ $1 == "$2" ]] && grep -qE -- "$3" "$tmp/out"; }
# shellcheck disable=SC2329
db() { [[ $(jq -r "$1" "$DB") == "$2" ]]; }
new() { check "$1" 0 "^pr#$2 u" new pr --title "$1" --why w --done d --check "make test" --check "look" "${@:3}"; }

new "new without --ready waits in triage" 1 --avoid "the API"
ok "the body has every part" db '.issues[0].body' $'## Why\n\nw\n\n## Done when\n\nd\n\n## Checks\n\n- make test\n- look\n\n## Do not\n\n- the API'
ok "only the missing labels were made" db '[.labels[].name] | sort | join(",")' needs-triage,ready-for-agent,ready-for-human
check "new without a check is refused" 2 check new pr --title t --why w --done d
check "start refuses a task in triage" 3 'is triage, not ready' start pr#1
new "new --ready" 2 --ready
check "ls shows both" 0 '^ready +pr#2 +new --ready' ls
SKOGAI_JSON=false check "SKOGAI_JSON=false prints text" 0 '^ready +pr#2' ls
SKOGAI_JSON=true check "SKOGAI_JSON=true prints JSON" 0 '"number":2' ls
check "a bad reference is a usage error" 2 'bad task' start pr2
check "an unknown project is a usage error" 2 'no project' start nope#1

HC_FAIL=1 check "start gives the task back when hc fails" 1 'is free again' start pr#2
ok "nobody has it" db '.issues[1].assignees | length' 0
check "start" 0 'pr-2: started \(t1\)' start pr#2
ok "the worker gets its command and the task" grep -qE "^hc run .*--name pr-2 --cwd $tmp/co/tmp/task-2 -- claude -x You have task pr#2" "$LOG"
ok "the worktree is on its branch" test "$(git -C "$tmp/co/tmp/task-2" branch --show-current)" = task/2
ok "the checkout stays clean" test -z "$(git -C "$tmp/co" status --porcelain)"
check "ls shows it as working" 0 '^working +pr#2' ls
check "a second start is refused" 3 'is working, not ready' start pr#2

new "a third task" 3 --ready
SKOGAI_TASK_WORKERS=1 check "start stops at the limit" 3 '1 task workers are running' start pr#3
jq '.issues[2].user.login = "stranger"' "$DB" >"$tmp/x" && mv "$tmp/x" "$DB"
check "a stranger's issue is refused" 3 'written by stranger' start pr#3
SKOGAI_TASK_AUTHORS="other, Stranger" HC_SENT=false check "a named author is allowed, a lost first message is reported" 1 'did not reach pr-3' start pr#3

rm "${LIVE:?}"/*
new "a fourth task" 4 --ready
HC_STATE=blocked check "a worker at a question is reported" 1 'pr-4 waits for a person \(trust this folder\)' start pr#4
ok "it stays claimed" db '.issues[3].assignees | length' 1

touch "$LIVE/skogai-orchestrator"
check "report" 0 '^u#c$' report "done" pr#2 --summary "It works" --pr link --check "make test: passed"
ok "the comment has the report" db '.issues[1].comment' $'**Done**: It works\n\nPull request: link\n\nChecks:\n\n- make test: passed'
ok "it is handed back" db '.issues[1] | "\(.assignees | length) \([.labels[].name] | join(","))"' "0 ready-for-human"
ok "the orchestrator hears of it" grep -qxF 'hc send skogai-orchestrator Task pr#2 is done: u#c' "$LOG"
check "ls shows it for a person" 0 '^human +pr#2' ls
check "show prints the state" 0 '^human  u$' show pr#2
check "show prints the report" 0 '^\*\*Done\*\*: It works' show pr#2
check "report says who was told" 0 'told skogai-orchestrator$' report "done" pr#2 --summary "It works"
HC_SEND_FAIL=1 check "a message that fails is said" 0 'did not get the message' report "done" pr#2 --summary "It works"
rm "$LIVE/skogai-orchestrator"
check "nobody to tell is said" 0 'nobody was told' report "done" pr#2 --summary "It works"
HC_REMOTE=1 check "an orchestrator on another machine is found" 0 'told far/t4$' report blocked pr#2 --summary "Which?"
ok "it hears of it there" grep -qxF 'hc send far/t4 Task pr#2 is blocked: u#c' "$LOG"
exit "$fail"
