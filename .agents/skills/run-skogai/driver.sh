#!/usr/bin/env bash
# Drive this checkout's `skogai` against a throwaway home, so commands that write are safe to run.
#
#   driver.sh run <command> [args...]   one skogai command in the sandbox (state is kept between runs)
#   driver.sh smoke                     reset, then a read and write flow through the real CLI
#   driver.sh test [name...]            the module tests, in parallel (default: all)
#   driver.sh reset                     empty the sandbox
#
# The sandbox is tmp/run-skogai/{home,state,repo}. Needs skogai, argc, jq, yq and usage.
# The sandbox is tmp/run-skogai/{home,state,repo}. Needs skogai, argc, jq and yq.
set -uo pipefail

hub=$(cd "$(dirname "${BASH_SOURCE[0]}")" && git rev-parse --show-toplevel)
box=$hub/tmp/run-skogai

# The real binary, not a mise shim: a shim looks for its config in $HOME, which the sandbox replaces.
tool() {
  (cd "$hub" && mise which "$1" 2>/dev/null) || command -v "$1" || {
    echo "driver: $1 not found; see Setup in SKILL.md" >&2
    return 1
  }
}

make_box() {
  local t path
  mkdir -p "$box/bin" "$box/state" "$box/repo" "$box/home/.claude" "$box/home/.codex" "$box/home/.gemini"
  [[ -d $box/repo/.git ]] || git init -q "$box/repo"
  for t in skogai argc jq yq usage; do
  for t in skogai argc jq yq; do
    path=$(tool "$t") || exit 1
    ln -sfn "$path" "$box/bin/$t"
  done
}

run() {
  case "${1:-}" in
  rules | settings | decisions | project | commands | env | usage | log | help | --help | --version) ;;
  *)
    echo "driver: '${1:-}' reaches past the sandbox (Herdr, systemd, mail, GitHub or this checkout); use its test instead" >&2
    return 2
    ;;
  esac
  make_box
  # env -i: CLAUDE_CONFIG_DIR, CODEX_HOME or XDG_* from the caller would point back at the real home.
  (cd "$box/repo" && env -i \
    HOME="$box/home" USER=sandbox TERM=dumb NO_COLOR=1 PATH="$box/bin:/usr/bin:/bin" \
    SKOGAI="$hub" SKOGAI_CONFIG_DIR="$hub/config" SKOGAI_LOCAL_DIR="$box/repo/.skogai" \
    SKOGAI_STATE_DIR="$box/state" SKOGAI_SYSTEM_DIR="$box/system" \
    skogai "$@")
}

reset() { rm -rf "$box"; }

fails=0
expect() { # expect <what> <wanted exit> <regex in output, or ""> <command...>
  local what=$1 want=$2 re=$3 out code
  shift 3
  out=$(run "$@" 2>&1)
  code=$?
  if [[ $code == "$want" && $out =~ $re ]]; then
    echo "ok   $what"
  else
    printf 'FAIL %s: skogai %s: exit %s, want %s and /%s/\n%s\n' "$what" "$*" "$code" "$want" "$re" "$out"
    fails=$((fails + 1))
  fi
}

smoke() {
  local decisions=$box/repo/.skogai/knowledge/decisions
  reset
  make_box # stops here when a tool is missing
  expect "the CLI starts" 0 '^skogai [0-9]' --version
  expect "it finds this checkout's commands" 0 "$hub/config/commands/skogai-rules" commands
  expect "an unknown subcommand is a usage error" 2 '' rules nope
  expect "project files parse" 0 '"name"' project show skogai
  expect "rules are missing in a new home" 3 '' rules check --strict
  expect "rules install" 0 '' rules install
  expect "rules are delivered" 0 '' rules check --strict
  expect "settings install" 0 '' settings install
  expect "settings are merged" 0 '' settings check --strict
  expect "a decision is written" 0 '' decisions new use-a --decider sandbox
  expect "and a second" 0 '' decisions new use-b --decider sandbox
  expect "one supersedes the other" 0 '' decisions supersede use-a use-b
  expect "the list shows it" 0 'superseded +use-a' decisions ls
  [[ -n $(ls "$box/home/.claude/rules" 2>/dev/null) ]] || {
    echo "FAIL no rules in the sandbox home"
    fails=$((fails + 1))
  }
  [[ -n $(ls "$decisions" 2>/dev/null) ]] || {
    echo "FAIL no records in $decisions"
    fails=$((fails + 1))
  }
  echo "$fails failed; look around in $box"
  ((fails == 0))
}

one_test() {
  local out code
  out=$(timeout 100 bash "$1" 2>&1)
  code=$?
  if ((code == 0)); then echo "ok   ${1##*/}"; else
    printf 'FAIL %s (exit %s)\n%s\n' "${1##*/}" "$code" "$(grep -v '^ok' <<<"$out")"
    return 1
  fi
}

tests() {
  local files=() n
  if (($#)); then
    for n in "$@"; do files+=("$hub/.skogai/tests/skogai-$n.test.sh"); done
  else
    files=("$hub"/.skogai/tests/*.test.sh)
  fi
  make_box
  export -f one_test
  # `mise use -g` only reaches PATH in a shell with mise activated, which an agent's often is not.
  export PATH=$box/bin:$PATH
  export -f one_test
  printf '%s\0' "${files[@]}" | xargs -0 -P "$(nproc)" -I{} bash -c 'one_test "$1"' _ {}
}

case "${1:-}" in
run | reset) "$@" ;;
smoke) smoke ;;
test)
  shift
  tests "$@"
  ;;
*)
  sed -n '2,9s/^# \{0,1\}//p' "${BASH_SOURCE[0]}"
  exit 2
  ;;
esac
