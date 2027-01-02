#!/usr/bin/env bash
# skogai triage against stub systemctl, journalctl and curl: what the model gets, and what is shown.
# How good a model is: skogai triage eval, which needs a running Ollama.
# Run: bash .skogai/tests/skogai-triage.test.sh   (needs argc, jq)
# shellcheck disable=SC2016 # checks expand their variables when they run
set -u

cmd=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/config/commands/skogai-triage
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failures=0
mkdir -p "$work/bin"
argc=$(mise which argc 2>/dev/null) || argc=$(command -v argc)
ln -s "$argc" "$work/bin/argc"

cat >"$work/bin/systemctl" <<STUB
#!/usr/bin/env bash
case "\$*" in
  *--user*--failed*) cat "$work/failed" ;;
  *"--user cat -- app.service") exit 0 ;;
  *" cat "*) exit 1 ;;
esac
STUB
cat >"$work/bin/journalctl" <<STUB
#!/usr/bin/env bash
echo "\$*" >>"$work/journal-args"
case "\$*" in *empty.service*) exit 0 ;; esac
printf '%s\n' 'all ok' 'ERROR disk is gone' "app.service: Failed with result 'exit-code'."
STUB
cat >"$work/bin/curl" <<STUB
#!/usr/bin/env bash
cat >"$work/request"
[[ ! -e "$work/down" ]] || exit 7
jq -n --arg content "\$(cat "$work/answer")" '{message: {\$content}}'
STUB
chmod +x "$work/bin/"*

run() {
  : >"$work/journal-args"
  rc=0
  out=$(env -u SKOGAI_JSON PATH="$work/bin:$PATH" "$cmd" "$@" 2>&1) || rc=$?
}
check() {
  if eval "$2"; then echo "ok   $1"; else
    echo "FAIL $1: rc=$rc out=$out"
    failures=1
  fi
}

echo 'app.service loaded failed failed The app' >"$work/failed"
echo '{"summary":"The disk is gone.","next":"the disk","evidence":[2,99]}' >"$work/answer"
run ls
check "ls names the failed units" '[[ $rc == 0 && $out == app.service ]]'
run run
check "run shows the cited line from the log" '[[ $rc == 0 ]] && grep -qF "| ERROR disk is gone" <<<"$out"'
check "run reads a user unit from the user journal" 'grep -q -- "--user --unit app.service" "$work/journal-args"'
check "the model gets numbered lines and the marked ones" '[[ $(jq -r ".messages[1].content" "$work/request") == *"2: ERROR disk is gone"*"harmless: 2" ]]'
check "systemd closing lines are left out" '! grep -q "Failed with result" "$work/request"'
check "the model gets no tools" '[[ $(jq "has(\"tools\")" "$work/request") == false ]]'
run run --json
check "--json drops a line number that is not in the log" '[[ $(jq -c .evidence <<<"$out") == "[\"ERROR disk is gone\"]" ]]'
run run other.service
check "a unit unknown to the user is read from the system journal" '[[ $rc == 0 ]] && ! grep -q -- "--user" "$work/journal-args"'
run run empty.service app.service
check "an empty log is exit 1 and the rest still runs" '[[ $rc == 1 ]] && grep -q "no readable log for empty.service" <<<"$out" && grep -q "disk is gone" <<<"$out"'

echo '{"summary":"Broken.","next":"x","evidence":[99]}' >"$work/answer"
run run
check "an answer without a real line is refused" '[[ $rc == 1 ]] && grep -q "no usable answer" <<<"$out"'
echo 'not json' >"$work/answer"
run run
check "an answer that is not JSON is refused" '[[ $rc == 1 ]]'
touch "$work/down"
run run
check "a server that is down is exit 1" '[[ $rc == 1 ]]'
: >"$work/failed"
run run
check "nothing failed is exit 0" '[[ $rc == 0 ]] && grep -q "nothing has failed" <<<"$out"'
run
check "no command is a usage error" '[[ $rc == 2 ]]'

exit "$failures"
