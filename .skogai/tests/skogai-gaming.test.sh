#!/usr/bin/env bash
# skogai gaming against stub systemctl, pgrep and pkill: what it picks, keeps and stops.
# Run: bash .skogai/tests/skogai-gaming.test.sh   (needs argc)
# shellcheck disable=SC2016 # stubs and checks expand their variables when they run
set -u

cmd=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/config/commands/skogai-gaming
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failures=0

mkdir -p "$work/bin" "$work/lists"
argc=$(mise which argc 2>/dev/null) || argc=$(command -v argc)
ln -s "$argc" "$work/bin/argc"
for t in bash env sed awk tr dirname readlink cat; do ln -s "$(command -v "$t")" "$work/bin/$t"; done
log=$work/log

# Three running services: two from quadlets (one kept), one not a quadlet.
cat >"$work/bin/systemctl" <<EOF
#!/usr/bin/env bash
case "\$*" in
  *list-units*) printf '%s\n' 'app.service loaded active running x' 'db.service loaded active running x' 'skognet-net.service loaded active running x' 'other.service loaded active running x' ;;
  *"show -p SourcePath --value other.service") echo /etc/systemd/user/other.service ;;
  *"show -p SourcePath --value "*) echo "$work/quadlets/\${*: -1}.container" ;;
  *stop*) echo "systemctl \$*" >>"$log" ;;
esac
EOF
# Only chrome is open.
printf '#!/usr/bin/env bash\n[ "$2" = chrome ]\n' >"$work/bin/pgrep"
printf '#!/usr/bin/env bash\necho "pkill $*" >>%q\n' "$log" >"$work/bin/pkill"
chmod +x "$work/bin/systemctl" "$work/bin/pgrep" "$work/bin/pkill"
printf 'chrome\nChatGPT\n' >"$work/lists/apps.list"
printf '# remote access\nskognet-*.service\n' >"$work/lists/keep.list"

run() {
  : >"$log"
  rc=0
  out=$(env PATH="$work/bin" SKOGAI_GAMING_DIR="$work/lists" SKOGAI_GAMING_QUADLETS="$work/quadlets" \
    "$cmd" "$@" 2>&1) || rc=$?
}
check() {
  if eval "$2"; then echo "ok   $1"; else
    echo "FAIL $1: rc=$rc out=$out log=$(cat "$log")"
    failures=1
  fi
}

run status
check "status lists the quadlet service" '[[ $rc == 0 ]] && grep -qx "  app.service" <<<"$out"'
check "status leaves out kept and non-quadlet" '! grep -qe skognet -e other <<<"$out"'
check "status lists only open apps" 'grep -qx "  chrome" <<<"$out" && ! grep -q ChatGPT <<<"$out"'

run on --dry-run
check "dry run changes nothing" '[[ $rc == 0 && ! -s $log ]]'

run on
check "on closes chrome" 'grep -qx "pkill -x chrome" "$log"'
check "on stops both quadlet services, one argument each" 'grep -qx "systemctl --user stop app.service db.service" "$log"'

run
check "no command is a usage error" '[[ $rc == 2 ]]'

exit "$failures"
