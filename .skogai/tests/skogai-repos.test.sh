#!/usr/bin/env bash
# install only adds and reads the global config; check names what is missing.
# Run: bash .skogai/tests/skogai-repos.test.sh   (needs argc, jq)
set -u

cmd=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/config/commands/skogai-repos
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin"
# shellcheck disable=SC2016 # the stub expands these when it runs
printf '%s\n' '#!/usr/bin/env bash' 'echo "$# $*" >"$LOG"' '[[ -z ${FAKE_FAIL:-} ]] || exit 3' 'echo "${FAKE_STATUS:-}"' >"$tmp/bin/mise"
chmod +x "$tmp/bin/mise"
export PATH=$tmp/bin:$PATH LOG=$tmp/log

fail=0
is() { # is <what> <got> <want>
  if [[ $2 == "$3" ]]; then echo "ok   $1"; else
    echo "FAIL $1: got '$2', want '$3'"
    fail=1
  fi
}

"$cmd" install --dry-run >/dev/null
is "install clones from the global config, skips dirty, passes flags on" "$(<"$LOG")" "8 -C $HOME bootstrap repos apply --skip-dirty --yes --dry-run"
"$cmd" install >/dev/null
is "install without flags passes no empty argument" "$(<"$LOG")" "7 -C $HOME bootstrap repos apply --skip-dirty --yes"
(FAKE_FAIL=1 "$cmd" install >/dev/null)
is "install fails when mise fails" $? 3

export FAKE_STATUS='{"repos":[{"path":"/a","state":"current"},{"path":"/b","state":"dirty"}]}'
out=$("$cmd" check)
is "check passes with current and dirty checkouts" "$?:$out" "0:ok repos"
export FAKE_STATUS='{"repos":[{"path":"/a","state":"current"},{"path":"/c","state":"missing"}]}'
out=$("$cmd" check)
is "check fails and names a missing one" "$?:$out" "1:FAIL repos: /c is missing"
(FAKE_FAIL=1 "$cmd" check >/dev/null 2>&1)
is "check fails when mise fails" $? 3
exit "$fail"
