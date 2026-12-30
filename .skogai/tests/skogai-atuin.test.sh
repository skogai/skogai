#!/usr/bin/env bash
# skogai atuin health against a stub atuin: fresh, stale, unparseable, missing.
# Run: bash .skogai/tests/skogai-atuin.test.sh   (needs argc)
set -u

cmd=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/config/commands/skogai-atuin
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failures=0 out="" rc=0

# toolbox: a PATH dir with the basic tools the check uses, and no atuin. argc may be a mise shim,
# which would need mise, so link the real one.
mkdir -p "$work/toolbox"
argc=$(mise which argc 2>/dev/null) || argc=$(command -v argc)
ln -s "$argc" "$work/toolbox/argc"
for t in bash env sed head date cat; do ln -s "$(command -v "$t")" "$work/toolbox/$t"; done

# case_ <status-output> <status-exit>: run the check with a stub atuin.
case_() {
  local d
  d=$(mktemp -d "$work/c.XXXX")
  mkdir -p "$d/bin"
  printf '%s\n' "$1" >"$d/out"
  # shellcheck disable=SC2016 # the stub expands $1 when it runs
  printf '#!/usr/bin/env bash\n[ "$1" = status ] || exit 99\ncat %q\nexit %s\n' "$d/out" "$2" >"$d/bin/atuin"
  chmod +x "$d/bin/atuin"
  rc=0
  out=$(env PATH="$d/bin:$work/toolbox" "$cmd" health 2>&1) || rc=$?
}

# expect <name> <rc> <line>: exit code and one exact output line.
expect() {
  if [[ $rc == "$2" ]] && grep -qxF -- "$3" <<<"$out"; then
    echo "ok   $1"
  else
    echo "FAIL $1: exit $rc, output: $out"
    failures=1
  fi
}

synced() { date -d "-$1 hours" '+Last sync: %Y-%m-%d %H:%M:%S.347674749 %:z:00'; }

case_ "$(printf 'Atuin v18\n\n[Local]\n%s\n' "$(synced 3)")" 0
expect "recent sync ok" 0 "ok atuin-sync: 3h ago"
case_ "$(synced 30)" 0
expect "stale sync fails" 1 "FAIL atuin-sync: last sync 30h ago"
case_ "$(synced 24)" 0
expect "exactly at the limit fails" 1 "FAIL atuin-sync: last sync 24h ago"
case_ "Last sync: never" 0
expect "unparseable sync line" 1 "FAIL atuin-sync: no Last sync: line"
# atuin doesn't zero-pad the hour: "0:15:46" between midnight and 10:00
# two days ago, so it is past the 24h limit at any time of day
early=$(date -d '2 days ago' '+%Y-%m-%d')
hours=$((($(date +%s) - $(date -d "$early 00:15:46" +%s)) / 3600))
case_ "Last sync: $early 0:15:46.289958728 $(date -d "$early" +%:z):00" 0
expect "unpadded hour parses" 1 "FAIL atuin-sync: last sync ${hours}h ago"
case_ "$(synced 1)" 2
expect "status exit wins" 1 "FAIL atuin-sync: atuin status exited 2"

rc=0
out=$(env PATH="$work/toolbox" "$cmd" health 2>&1) || rc=$?
expect "atuin not on PATH" 1 "FAIL atuin-sync: atuin not found"

exit "$failures"
