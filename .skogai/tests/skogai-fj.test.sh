#!/usr/bin/env bash
# Tests for config/commands/skogai-fj against stub fj and fnox: no server, no secret.
# Run: bash .skogai/tests/skogai-fj.test.sh   (needs jq)
# Leaves its few small files in a mktemp folder.
set -u

hub=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
work=$(mktemp -d)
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

echo '{"hosts":{}}' >"$keys"
touch "$work/locked"
run whoami
check "no secret is exit 1" [ "$rc" = 1 ]
run auth list
check "auth needs no token" last "auth list"

if command -v usage >/dev/null; then
  { printf 'name skogai\nbin skogai\n' && cat "$hub/config/commands/skogai-fj.usage.kdl"; } >"$work/spec.kdl"
  check "the usage sidecar parses" usage generate md -f "$work/spec.kdl" --out-file "$work/spec.md"
fi

echo "$((count - fails))/$count passed"
[ "$fails" = 0 ]
