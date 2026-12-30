#!/usr/bin/env bash
# Tests for config/commands/skogai-fj against stub fj and fnox: no server, no secret.
# Run: bash .skogai/tests/skogai-fj.test.sh   (needs jq)
# Leaves its few small files in a mktemp folder.
set -u

hub=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
work=$(mktemp -d)
real_path=$PATH
fails=0 count=0 out="" rc=0
export WORK=$work XDG_DATA_HOME=$work/data PATH=$work/bin:$PATH
keys=$work/data/forgejo-cli/keys.json
mkdir -p "$work/bin" "$work/data/forgejo-cli"

check() {
  count=$((count + 1))
  if "${@:2}"; then echo "ok   $1"; else
    echo "FAIL $1: rc=$rc out=$out calls=$(cat "$work/calls") err=$(cat "$work/err")"
    fails=$((fails + 1))
  fi
}
run() {
  rc=0
  : >"$work/calls"
  out=$("$hub/config/commands/skogai-fj" "$@" 2>"$work/err") || rc=$?
}
last() { [[ $(tail -1 "$work/calls") == "$1" ]]; }
token_is() { [[ $(jq -r '.hosts["git.skogai.se"].token' "$keys") == "$1" ]]; }
no_leak() { ! grep -q sekrit "$work/calls" "$work/err" && [[ $out != *sekrit* ]]; }

# Like fj 0.7: add-token does not replace an entry, logout takes it out.
cat >"$work/bin/fj" <<'STUB'
#!/usr/bin/env bash
echo "$*" >>"$WORK/calls"
k=$XDG_DATA_HOME/forgejo-cli/keys.json
[[ -f $k ]] || echo '{"hosts":{}}' >"$k"
case "$*" in
*add-token*) new=$(jq --arg t "$(cat)" '.hosts["git.skogai.se"] //= {token: $t}' "$k") && echo "$new" >"$k" ;;
"auth logout"*) new=$(jq '.hosts |= with_entries(select(.key != "git.skogai.se"))' "$k") && echo "$new" >"$k" ;;
*fail*) exit 7 ;;
*"user repos") printf '%s\n' '- skogai/cli' '- skogai/config' 'Showing 1—2 of 2 results (1/1)' ;;
*"issue search"*) printf '%s\n' '1 issue' '#1: Say: hi (by skogix)' ;;
*"milestone search"*) printf '%s\n' '1 milestones' 'First: one (open) 0 open, 0 closed' ;;
esac
STUB
cat >"$work/bin/fnox" <<'STUB'
#!/usr/bin/env bash
[[ ! -e $WORK/locked ]] || exit 1
printf sekrit
STUB
chmod +x "$work/bin/fj" "$work/bin/fnox"

run whoami
check "a missing token comes from fnox" token_is sekrit
check "the host is set" last "-H git.skogai.se whoami"
check "the token is never printed or an argument" no_leak

run issue view 3
check "a stored token is used as it is" [ "$(wc -l <"$work/calls")" = 1 ]
run issue fail
check "fj's exit code passes through" [ "$rc" = 7 ]
run -H codeberg.org whoami
check "-H picks another host" last "-H codeberg.org whoami"
run whoami --host=codeberg.org
check "--host= picks another host" last "whoami --host=codeberg.org"

echo '{"hosts":{"git.skogai.se":{"token":""}}}' >"$keys"
run whoami
check "an empty token is replaced" token_is sekrit
echo '{"hosts":{"git.skogai.se":{"token":"old"}}}' >"$keys"
run login
check "login replaces a stored token" token_is sekrit

run __complete repos -- skogai fj repo view skogai/co
check "repos complete" [ "$out" = skogai/config ]
run __complete issues -- skogai fj issue view -R up ""
check "issues carry their title" [ "$out" = "1:Say: hi (by skogix)" ]
check "a typed remote is used" last "-H git.skogai.se issue search -R up"
run __complete after:milestone=milestones+ -- skogai fj issue edit 1 milestone ""
check "a value after a subcommand completes" [ "$out" = 'First\: one' ]
run __complete repos -- skogai fj repo view zzz
check "nothing found fails, or TAB offers files" [ "$rc" = 1 ]
run __complete repos+ -- skogai fj repo labels zzz
check "beside subcommands it does not fail" [ "$rc" = 0 ]

echo '{"hosts":{}}' >"$keys"
run __complete repos -- skogai fj repo view ""
check "TAB never logs in" [ ! -s "$work/calls" ]
touch "$work/locked"
run whoami
check "no secret is exit 1" [ "$rc" = 1 ]
run auth list
check "auth needs no token" last "auth list"

if command -v usage >/dev/null; then
  { printf 'name skogai\nbin skogai\n' && cat "$hub/config/commands/skogai-fj.usage.kdl"; } >"$work/spec.kdl"
  usage lint "$work/spec.kdl" >"$work/lint" 2>&1
  rc=$?
  check "the usage sidecar has no errors" [ "$rc" = 0 ]
  { printf 'name fj\nbin fj\ncmd issue {\n' && "$hub/config/commands/skogai-fj" __spec issue && echo '}'; } >"$work/issue.kdl"
  usage lint "$work/issue.kdl" >"$work/lint" 2>&1
  rc=$?
  check "a mounted part has no errors" [ "$rc" = 0 ]
  # The parser has to follow a subcommand that comes after a value.
  out=$(usage complete-word -f "$work/issue.kdl" -- fj issue edit 1 labels --a 2>"$work/err")
  check "flags complete after a value" [ "${out%%[[:space:]]*}" = --add ]
fi
# The generator writes beside itself, so run a copy, with a stub fj that only has help.
mkdir -p "$work/gen/skogai-fj.usage.d" "$work/help-bin"
cp "$hub/config/commands/skogai-fj.usage.py" "$work/gen/"
cat >"$work/help-bin/fj" <<'STUB'
#!/usr/bin/env bash
case "$*" in
-h) printf '%s\n' 'Usage: fj [OPTIONS] <COMMAND>' '' 'Commands:' '  wiki    Wiki pages' '  whoami  Show the user' '' \
  'Options:' '  -H, --host <HOST>  The host' '  -h, --help  Print help' ;;
"wiki -h") printf '%s\n' 'Usage: fj wiki <COMMAND>' '' 'Commands:' '  view  View a page' ;;
*) printf '%s\n' "Usage: fj ${*% -h}" ;;
esac
STUB
chmod +x "$work/help-bin/fj"
generate() { PATH=$work/help-bin:$real_path "$work/gen/skogai-fj.usage.py" "$@"; }
echo old >"$work/gen/skogai-fj.usage.d/old.kdl"
check "the generator runs" generate
check "a leftover part file is removed" [ ! -e "$work/gen/skogai-fj.usage.d/old.kdl" ]
check "a current part file is written" grep -q '^cmd "view"' "$work/gen/skogai-fj.usage.d/wiki.kdl"
check "--check passes after the generator" generate --check

if PATH=$real_path command -v fj >/dev/null; then
  check "the sidecar matches the installed fj" env PATH="$real_path" "$hub/config/commands/skogai-fj.usage.py" --check
fi

echo "$((count - fails))/$count passed"
[ "$fails" = 0 ]
