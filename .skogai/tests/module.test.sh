#!/usr/bin/env bash
# Tests for config/commands/module: a folder as a skogai module.
# Run: bash .skogai/tests/module.test.sh
# shellcheck disable=SC2016 # part bodies are scripts; they expand when the parts run
set -u

hub=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fails=0 count=0 out="" rc=0

check() {
  count=$((count + 1))
  if "${@:2}"; then echo "ok   $1"; else
    echo "FAIL $1: rc=$rc out=$out"
    fails=$((fails + 1))
  fi
}
run() {
  rc=0
  out=$("$@" 2>"$work/err") || rc=$?
}
part() { # part <path> <body>
  mkdir -p "$(dirname "$1")"
  printf '#!/usr/bin/env bash\n%s\n' "$2" >"$1"
  chmod +x "$1"
}

# A module "demo" in a fresh commands dir, linked like the real ones.
cmds=$work/commands
mkdir -p "$cmds/demo"
ln -s "$hub/config/commands/module" "$cmds/skogai-demo"
printf '# demo\n\nA module for tests.\n' >"$cmds/demo/README.md"
part "$cmds/demo/hello" '# Say hello
echo "hello $*"; exit 7'
part "$cmds/demo/health.d/10-a" 'echo "ok a $SKOGAI_MODULE"'
part "$cmds/demo/health.d/20-b" 'echo "FAIL b: $1"; exit 3'
printf 'not executable\n' >"$cmds/demo/health.d/30-plain"
part "$cmds/demo/health.d/.hidden" 'echo hidden'
part "$cmds/demo/tests/one.test.sh" 'echo "ok one in $(basename "$SKOGAI_MODULE_DIR")"'
d="$cmds/skogai-demo"

run "$d" hello world
check "single verb: own exit code" test "$rc" = 7
check "single verb: arguments passed" test "$out" = "hello world"

run "$d" health arg1
check ".d: parts in order, args passed" test "$out" = "$(printf 'ok a demo\nFAIL b: arg1')"
check ".d: a failing part makes exit 1" test "$rc" = 1
check ".d: part names on stderr" grep -qx '# health.d/10-a' "$work/err"
check ".d: non-executable and hidden skipped" test "$(grep -c '^#' "$work/err")" = 2

run "$d" test
check "tests/ runs as test" test "$out" = "ok one in demo"
check "tests/: exit 0 when all pass" test "$rc" = 0

run "$d" nope
check "unknown verb exits 2" test "$rc" = 2

run "$d"
check "help: about from README" grep -qx 'skogai demo: A module for tests.' <<<"$out"
check "help: verb help from comment" grep -q 'hello  *Say hello' <<<"$out"
check "help: lists .d and tests verbs" test "$(grep -cE '^  (health|test) ' <<<"$out")" = 2

run "$d" --usage
check "usage: one cmd per verb" test "$(grep -c '    cmd ' <<<"$out")" = 3
if command -v usage >/dev/null; then
  {
    printf 'name skogai\nbin skogai\n'
    printf '%s\n' "$out"
  } >"$work/spec.kdl"
  check "usage: spec parses" usage generate md -f "$work/spec.kdl" --out-file "$work/spec.md"
fi

check "usage: no effect when parts don't declare one" test "$(grep -c 'effect=' <<<"$out")" = 0
part "$cmds/demo/show" '# effect: read'
part "$cmds/demo/check.d/a" '# effect: read'
part "$cmds/demo/check.d/b" '# effect: write'
run "$d" --usage
check "usage: a part's own effect" grep -q 'cmd show help="" effect=read' <<<"$out"
check "usage: .d takes its strongest effect" grep -q 'cmd check help=.* effect=write' <<<"$out"

run "$hub/config/commands/module"
check "run directly: exits 2" test "$rc" = 2

if command -v skogai >/dev/null; then
  run env -u SKOGAI_JSON SKOGAI_COMMANDS="$cmds" skogai demo health x
  check "through skogai: same result" test "$rc" = 1 -a "$(wc -l <<<"$out")" = 2
fi

# skogai module new (built into the CLI): a fresh module from this hub's
# module.template/, into a scratch root.
if command -v skogai >/dev/null; then
  new() { # new <commands dir with the runner> <args>
    run env -u SKOGAI_JSON SKOGAI_COMMANDS="$1" skogai module new "${@:2}"
  }
  hubcmds=$hub/config/commands
  root=$work/root
  mkdir -p "$root"
  new "$hubcmds" fresh --dir "$root"
  check "new: exits 0, prints the folder" test "$rc" = 0 -a "$out" = "$root/fresh"
  check "new: links skogai-<name> to the runner" test "$(readlink "$root/skogai-fresh")" = "$hub/config/commands/module"
  check "new: name filled in everywhere" test -z "$(grep -rlF '{{name}}' "$root/fresh")"
  run "$root/skogai-fresh"
  check "new: help shows the README line" grep -qx 'skogai fresh: fresh: one line on what this module is (shown by `skogai fresh`).' <<<"$out"
  run "$root/skogai-fresh" health
  check "new: health passes" test "$rc" = 0 -a "$out" = "ok fresh-example"
  run "$root/skogai-fresh" test
  check "new: its tests run and pass" test "$rc" = 0 -a "$out" = "ok   example check passes"
  run "$root/skogai-fresh" --usage
  check "new: usage names health and test" test "$(grep -cE '    cmd (health|test) .*effect=read' <<<"$out")" = 2

  # Dropped in by hand: a copy of the template, then `new` only fills and links.
  cp -R "$hub/config/commands/module.template" "$root/dropped"
  part "$root/dropped/hello" '# Say hello from {{name}}
echo "hello from {{name}}"'
  new "$hubcmds" dropped --dir "$root"
  check "drop-in: kept and linked" test "$rc" = 0 -a -L "$root/skogai-dropped"
  run "$root/skogai-dropped" hello
  check "drop-in: own verb filled in" test "$out" = "hello from dropped"
  run "$root/skogai-dropped" test
  check "drop-in: tests pass" test "$rc" = 0

  new "$hubcmds" fresh --dir "$root"
  check "new: an existing module is refused" test "$rc" = 2
  new "$hubcmds" help --dir "$root"
  check "new: a reserved name is refused" test "$rc" = 2 -a ! -e "$root/help"
  new "$hubcmds" Bad_Name --dir "$root"
  check "new: a bad name is usage" test "$rc" = 2 -a ! -e "$root/Bad_Name"
  new "$hubcmds"
  check "new: no name is usage" test "$rc" = 2

  # Beside the runner (no --dir) the link is relative.
  cp -R "$hub/config/commands/." "$work/copy"
  new "$work/copy" beside
  check "new beside the runner: relative link" test "$rc" = 0 -a "$(readlink "$work/copy/skogai-beside")" = module
  run "$work/copy/skogai-beside" test
  check "new beside the runner: tests pass" test "$rc" = 0
fi

echo "$fails of $count failed"
[ "$fails" = 0 ]
