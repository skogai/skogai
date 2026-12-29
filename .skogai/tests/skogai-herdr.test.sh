#!/usr/bin/env bash
# up starts missing panes, revives bare shells, and leaves live agents and other programs alone.
# Run: bash .skogai/tests/skogai-herdr.test.sh   (needs argc, jq)
set -u

cmd=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/config/commands/skogai-herdr
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export SKOGAI_HERDR_PANES=$tmp/panes.json LOG=$tmp/log
mkdir "$tmp/bin"
cat >"$tmp/bin/hc" <<'S'
#!/usr/bin/env bash
echo "$*" >>"$LOG"
case "$1 $2" in
"get alive") echo '{"address":"t1","state":"live","status":{"app":"claude-code","state":"idle"}}' ;;
"get shell") echo '{"address":"t2","state":"live","status":null,"foreground":{"name":"atuin","argv":["atuin","pty-proxy","--shell","/usr/bin/zsh"]}}' ;;
"get other") echo '{"address":"t3","state":"live","status":null,"foreground":{"name":"vim","argv":["vim","x"]}}' ;;
"get dozing") echo '{"address":"t5","state":"live","status":null,"foreground":{"name":"bash","argv":["bash","/x/herdr/asleep","dozing","role"]}}' ;;
"get booting") echo '{"address":"t6","state":"live","status":null,"foreground":{"name":"bash","argv":["bash"]}}' ;;
"get roused") echo '{"address":"t7","state":"live","status":{"app":"claude-code","state":"done"}}' ;;
"get "*) exit 3 ;;
"run "*) echo '{"address":"t4"}' ;;
esac
S
printf '#!/usr/bin/env bash\nexit 1\n' >"$tmp/bin/herdr-app" # no window open
chmod +x "$tmp/bin/"*
PATH=$tmp/bin:$PATH
jq -n '{space:"s",panes:[("alive","shell","other","gone")|{name:.,cwd:"~/x",argv:["agent"]}]}' >"$SKOGAI_HERDR_PANES"

fail=0
# check <what> <pane> <exit> <a line hc must get, or !verb it must not get>
check() {
  local rc=0 ok=1
  : >"$LOG"
  "$cmd" up "$2" >/dev/null 2>&1 || rc=$?
  [[ $rc == "$3" ]] || ok=0
  if [[ $4 == !* ]]; then
    ! grep -qE "^(${4#!})" "$LOG" || ok=0
  else
    grep -qxF -- "$4" "$LOG" || ok=0
  fi
  if ((ok)); then echo "ok   $1"; else
    echo "FAIL $1: exit $rc, hc got: $(tr '\n' ';' <"$LOG")"
    fail=1
  fi
}
check "live agent is left alone" alive 0 '!run|send'
check "bare shell gets its agent back" shell 0 'send t2 agent'
check "another program is left alone" other 1 '!run|send'
check "missing pane is started" gone 0 "run --bg --json --no-parent --name gone --cwd $HOME/x --keep -- agent"
check "unknown pane is refused" nope 2 '!run|send'

# A pane with a template starts asleep, and is not kept over a reboot
jq '.panes += [("dozing","new","booting","roused")|{name:.,cwd:"~/x",template:"role"}]' "$SKOGAI_HERDR_PANES" >"$tmp/p" && mv "$tmp/p" "$SKOGAI_HERDR_PANES"
check "a sleeping pane is left alone" dozing 0 '!run|send'
check "a pane with a template starts asleep" new 0 "run --bg --json --no-parent --name new --cwd $HOME/x -- ${cmd%/*}/herdr/asleep new role"

check "a crew pane that is still starting is never typed into" booting 0 '!run|send'
: >"$LOG"
"$cmd" up >/dev/null 2>&1
if ! grep -qE '(get|--name) (dozing|new|booting|roused)' "$LOG"; then echo "ok   up alone leaves the crew out"; else
  echo "FAIL up alone leaves the crew out: hc got: $(tr '\n' ';' <"$LOG")"
  fail=1
fi
: >"$LOG"
"$cmd" crew off >/dev/null 2>&1
if [[ $(grep '^kill' "$LOG") == "kill dozing" ]]; then echo "ok   crew off closes only sleeping panes"; else
  echo "FAIL crew off closes only sleeping panes: hc got: $(tr '\n' ';' <"$LOG")"
  fail=1
fi

# asleep_check <what> <keys typed> <expected last argument of the agent>
mkdir "$tmp/templates"
printf -- '---\nname: role\ndescription: d: e\ncommand: %s --flag\n---\n\nBody\n---\nmore\n' "$tmp/bin/agent" >"$tmp/templates/role.md"
# shellcheck disable=SC2016 # meant literally
printf '#!/usr/bin/env bash\nprintf "%%s|" "$@" >"$LOG"\n' >"$tmp/bin/agent"
chmod +x "$tmp/bin/agent"
asleep_check() {
  local got
  printf '%b' "$2" | HERDR_CORE_CONFIG=$tmp "${cmd%/*}/herdr/asleep" dozing role >/dev/null 2>&1
  got=$(<"$LOG")
  if [[ $got == "--flag|"*"Body"$'\n---\nmore\n\n'"$3|" ]]; then echo "ok   $1"; else
    echo "FAIL $1: agent got: $got"
    fail=1
  fi
}
# shellcheck disable=SC2016 # meant literally
asleep_check "a pasted task keeps its lines" '\e[200~one\ntwo "$(x)"\e[201~\r' $'one\ntwo "$(x)"'
asleep_check "enter alone wakes it without a task" '\r' 'You have no task yet. For this first message, answer only: ready.'

# With a window open that lacks the pane's own space, up makes it; ~/ in argv is the home folder
cp "$tmp/bin/herdr-app" "$tmp/no-window"
cat >"$tmp/bin/herdr-app" <<'S'
#!/usr/bin/env bash
echo "app $*" >>"$LOG"
[[ "$1 $2" != "do space.new" ]] || touch "$LOG.space"
[[ $1 == ls ]] || exit 0
[[ -e $LOG.space ]] && s='{"id":"sp9","name":"own","machine":null,"tabs":[{"id":"tb1","terminals":[{"terminal":"t4","pane":"p1"}]}]}'
echo "{\"spaces\":[${s:-}]}"
S
chmod +x "$tmp/bin/herdr-app"
jq '.panes += [{name:"far",space:"own",cwd:"~/y",argv:["agent","~/z"]}]' "$SKOGAI_HERDR_PANES" >"$tmp/p" && mv "$tmp/p" "$SKOGAI_HERDR_PANES"
check "a missing space is made" far 0 "app do space.new --name own --folder $HOME/y --focus false"
check "a home path in argv is expanded" far 0 "run --bg --json --no-parent --name far --cwd $HOME/y --keep -- agent $HOME/z"
check "an existing space is reused" far 0 '!app do space.new'
mv "$tmp/no-window" "$tmp/bin/herdr-app"

# install starts the agents only where the timer is enabled, and never fails because of them
cat >"$tmp/bin/mise" <<'S'
#!/usr/bin/env bash
echo "mise $*" >>"$LOG"
S
cat >"$tmp/bin/systemctl" <<'S'
#!/usr/bin/env bash
[[ $2 != is-enabled || -n ${TIMER_ON:-} ]]
S
cat >"$tmp/bin/steer" <<'S'
#!/usr/bin/env bash
echo "steer $*" >>"$LOG"
exit 1
S
chmod +x "$tmp/bin/"*
# install_check <what> <TIMER_ON value> <0 when hc must start "gone", else 1>
install_check() {
  local rc=0 ran=0
  : >"$LOG"
  TIMER_ON=$2 "$cmd" install >/dev/null 2>&1 || rc=$?
  grep -q '^run .*--name gone' "$LOG" || ran=1
  if [[ $rc == 0 && $ran == "$3" ]] && grep -q '^mise ' "$LOG"; then echo "ok   $1"; else
    echo "FAIL $1: exit $rc, hc got: $(tr '\n' ';' <"$LOG")"
    fail=1
  fi
}
install_check "install without the timer starts no agents" "" 1
install_check "install with the timer starts them, and a stuck pane does not fail it" 1 0
# Steer's own installer runs too (its failure is only a warning), but not for another Herdr App home
steer_check() {
  local ran=0
  : >"$LOG"
  HERDR_APP_HOME=$2 "$cmd" install >/dev/null 2>&1 || ran=failed
  [[ $ran == failed ]] || ! grep -qxF 'steer init --herdr-mods' "$LOG" || ran=1
  if [[ $ran == "$3" ]]; then echo "ok   $1"; else
    echo "FAIL $1: $ran, got: $(tr '\n' ';' <"$LOG")"
    fail=1
  fi
}
steer_check "install runs Steer's installer" "" 1
steer_check "install leaves Steer out of another home" "$tmp/home" 0
exit "$fail"
