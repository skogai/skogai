#!/usr/bin/env bash
# Tests for config/commands/skogai-mail against a stub curl: nothing is sent.
# Run: bash .skogai/tests/skogai-mail.test.sh   (needs argc, jq, git)
set -u

hub=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fails=0 count=0 out="" rc=0

check() {
	count=$((count + 1))
	if "${@:2}"; then echo "ok   $1"; else
		echo "FAIL $1: rc=$rc out=$out err=$(cat "$work/err")"
		fails=$((fails + 1))
	fi
}
mail() {
	rc=0
	for f in args headers body; do : >"$work/$f"; done
	out=$("$hub/config/commands/skogai-mail" "$@" 2>"$work/err") || rc=$?
}
sent() { jq -r "$1" "$work/body"; }
url() { grep -o 'https\?://.*' "$work/args"; }

# The stub writes down what it was asked and answers from $work/answer and $work/status.
stub() {
	printf '%s\n' "$@" >"$STUB/args"
	local answer
	answer=$(cat "$STUB/answer")
	while [ $# -gt 0 ]; do
		case $1 in
		-H) case $2 in @*) cat "${2#@}" >>"$STUB/headers" ;; esac ;;
		--data-binary) cat "${2#@}" >"$STUB/body" ;;
		http*/api/send) answer='{"id":9,"to":"x@skogai.se","receipt":"ok"}' ;;
		esac
		shift
	done
	printf '%s\n%s' "$answer" "$(cat "$STUB/status")"
}
mkdir -p "$work/bin"
{
	echo '#!/usr/bin/env bash'
	declare -f stub
	echo 'stub "$@"'
} >"$work/bin/curl"
chmod +x "$work/bin/curl"
export STUB=$work PATH=$work/bin:$PATH AGENTMAIL_TOKEN=secret-token SKOGAI_AGENT=Claude
unset SKOGAI_JSON AGENTMAIL_URL
echo 200 >"$work/status"

git init -q "$work/Checkout"
cd "$work/Checkout" || exit 1

echo '{"messages":[{"id":7,"read_at":null,"created_at":"2026-12-01T10:00:00Z","to_addr":"claude+x@skogai.se","from_addr":"goose@skogai.se","subject":"hi \u001b[31mred"}]}' >"$work/answer"
mail inbox
check "inbox: agent and repo, lowercased, directory name without a remote" \
	grep -q 'agent=claude&repo=checkout$' "$work/args"
check "inbox: unread is marked" grep -qE '^7 +\* +2026-12-01T10:00 ' <<<"$out"
check "inbox: control characters are dropped" test "${out//$'\033'/}" = "$out"
check "the token is a header" grep -qx 'Authorization: Bearer secret-token' "$work/headers"
check "the token is not an argument" test "$(grep -c secret-token "$work/args")" = 0

git remote add origin git@github.com:skogai/AgentMail.git
mail inbox --unread --limit 5
check "inbox: repo from the origin remote" test "$(url)" = \
	"https://agentmail.skogai.se/api/inbox?limit=5&agent=claude&repo=agentmail&unread=1"
mail inbox --all
check "inbox --all: every mailbox" test "$(url)" = "https://agentmail.skogai.se/api/inbox?limit=50"
mail inbox --all --agent goose
check "inbox --all --agent: every repo of one agent" test "$(url)" = \
	"https://agentmail.skogai.se/api/inbox?limit=50&agent=goose"
SKOGAI_JSON=true mail inbox
check "SKOGAI_JSON=true prints JSON" test "$(jq '.[0].id' <<<"$out")" = 7
SKOGAI_JSON=false mail inbox
check "SKOGAI_JSON=false prints text" test "${out:0:1}" = 7

mail send goose+cli "Hello there" "line one"
check "send: from this mailbox" test "$(sent .from)" = claude+agentmail
check "send: to, subject, text" test "$(sent '[.to, .subject, .text] | join("|")')" = "goose+cli|Hello there|line one"
check "send: says what it did" test "$out" = "sent #9 to x@skogai.se"
mail send goose "From stdin" <<<$'a\n\n"b"'
check "send: text from standard input" test "$(sent .text)" = $'a\n\n"b"'
mail send goose empty </dev/null
check "send: an empty message exits 2 and sends nothing" test "$rc" = 2 -a ! -s "$work/body"

msg() { jq -n --arg a "$1" --arg s "$2" '{id: 4, agent: $a, to_addr: "\($a)+cli@skogai.se", from_addr: "goose@skogai.se", from_name: "", subject: $s, text: "body", html: "", message_id: "<m@x>", created_at: "2026-12-01T10:00:00Z"}' >"$work/answer"; }
msg claude Plan
mail read 4
check "read: headers and text" grep -qx 'body' <<<"$out"
mail reply 4 "sure"
check "reply: from the mailbox it was sent to, back to the sender" \
	test "$(sent '[.from, .to, .subject, .in_reply_to] | join("|")')" = \
	"claude+cli@skogai.se|goose@skogai.se|Re: Plan|<m@x>"
msg claude "RE: Plan"
mail reply 4 "sure"
check "reply: Re: is not added twice" test "$(sent .subject)" = "RE: Plan"
msg amp Plan
mail reply 4 "sure"
check "reply: another agent's message exits 3" test "$rc" = 3
check "reply: and sends nothing" test ! -s "$work/body"

mail read ../inbox
check "read: an ID that is not a number exits 2" test "$rc" = 2
echo 401 >"$work/status"
echo '{"error":"unauthorized"}' >"$work/answer"
mail inbox
check "a refused request exits 1 with the reason" test "$rc" = 1 -a -z "$out"
check "the reason" grep -q 'unauthorized (HTTP 401)' "$work/err"
AGENTMAIL_TOKEN="" mail inbox
check "no token: says how to grant it" grep -q 'mise x --secrets AGENTMAIL_TOKEN' "$work/err"
SKOGAI_AGENT="" mail inbox
check "no agent: exits 2 and asks nothing" test "$rc" = 2 -a ! -s "$work/args"
check "no agent: says what to set" grep -q 'set SKOGAI_AGENT' "$work/err"
cd "$work" || exit 1
mail inbox
check "outside a repo: exits 2 and asks nothing" test "$rc" = 2 -a ! -s "$work/args"

mail nope
check "an unknown command is a usage error" test "$rc" = 2 -a ! -s "$work/args"
mail --help
check "--help exits 0" test "$rc" = 0

if command -v usage >/dev/null; then
	{ printf 'name skogai\nbin skogai\n' && cat "$hub/config/commands/skogai-mail.usage.kdl"; } >"$work/spec.kdl"
	check "the usage sidecar parses" usage generate md -f "$work/spec.kdl" --out-file "$work/spec.md"
fi

echo "$((count - fails))/$count passed"
[ "$fails" = 0 ]
