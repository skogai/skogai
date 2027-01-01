#!/usr/bin/env bash
# skogai service against a stub systemctl: what it lists, and that off lasts until on.
# Run: bash .skogai/tests/skogai-service.test.sh   (needs argc)
# shellcheck disable=SC2016 # checks expand their variables when they run
set -u

cmd=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/config/commands/skogai-service
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failures=0
log=$work/log
mkdir -p "$work/bin" "$work/quadlets/app" "$work/config/systemd/user"
argc=$(mise which argc 2>/dev/null) || argc=$(command -v argc)
ln -s "$argc" "$work/bin/argc"
touch "$work/quadlets/app/app.container" "$work/quadlets/app/app.network" "$work/config/systemd/user/own.service"

cat >"$work/bin/systemctl" <<STUB
#!/usr/bin/env bash
echo "\$*" >>"$log"
case "\$*" in
  *is-active*) echo active ;;
  *" show "*)
    # Every sample adds far more CPU time than the sample lasts.
    n=\$(grep -c ' show ' "$log")
    printf '%s\n' Id=app.service ActiveState=active MemoryCurrent=104857600 MemorySwapCurrent=209715200 CPUUsageNSec=\${n}0000000000 NRestarts=3 DropInPaths= ''
    printf '%s\n' Id=own.service ActiveState=inactive 'MemoryCurrent=[not set]' MemorySwapCurrent=18446744073709551615 'CPUUsageNSec=[not set]' NRestarts=0 DropInPaths= ;;
  *" start bad.service"*) exit 1 ;;
esac
STUB
chmod +x "$work/bin/systemctl"

run() {
  : >"$log"
  rc=0
  out=$(env PATH="$work/bin:$PATH" XDG_CONFIG_HOME="$work/config" SKOGAI_SERVICE_SAMPLE=0.05 \
    SKOGAI_SERVICE_QUADLETS="$work/quadlets" "$cmd" "$@" 2>&1) || rc=$?
}
check() {
  if eval "$2"; then echo "ok   $1"; else
    echo "FAIL $1: rc=$rc out=$out log=$(cat "$log")"
    failures=1
  fi
}
# shellcheck disable=SC2034 # used inside the checks
dropin=$work/config/systemd/user/app.service.d/90-skogai-off.conf

run ls
check "ls shows CPU, memory, swap and restarts" '[[ $rc == 0 ]] && grep -qE "^app +active +[1-9][0-9]+% +100 +200 +3$" <<<"$out"'
check "ls hides stopped services" '! grep -q "^own" <<<"$out"'
run ls --all
check "ls --all shows them, unset counters as 0" 'grep -qE "^own +inactive +0% +0 +0 +0$" <<<"$out"'

run off app
check "off stops it and writes the drop-in" '[[ $rc == 0 && -f $dropin ]] && grep -qx -- "--user stop app.service" "$log"'
check "off reloads before it stops" '[[ $(head -1 "$log") == "--user daemon-reload" ]]'
run start app
check "start refuses a service that is off" '[[ $rc == 3 ]] && ! grep -q " start " "$log"'
run on app
check "on removes the drop-in and starts it" '[[ $rc == 0 && ! -e ${dropin%/*} ]] && grep -qx -- "--user start app.service" "$log"'

run stop app own
check "stop takes several" 'grep -qx -- "--user stop app.service own.service" "$log"'
touch "$work/config/systemd/user/bad.service"
run start bad
check "a failed start is exit 1" '[[ $rc == 1 ]]'
run stop nope
check "an unknown service is a usage error" '[[ $rc == 2 ]] && ! grep -q stop "$log"'
run
check "no command is a usage error" '[[ $rc == 2 ]]'

exit "$failures"
