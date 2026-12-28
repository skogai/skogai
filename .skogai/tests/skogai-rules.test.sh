#!/usr/bin/env bash
# skogai rules delivers to a throwaway home and touches nothing else in it.
# Run: bash .skogai/tests/skogai-rules.test.sh   (needs argc, jq, yq)
set -uo pipefail

cmd=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/config/commands/skogai-rules
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fails=0 count=0
is() { # is <what> <got> <want>
  count=$((count + 1))
  if [[ $2 == "$3" ]]; then echo "ok   $1"; else
    echo "FAIL $1: got '$2', want '$3'"
    fails=$((fails + 1))
  fi
}
# Tools may be mise shims, which look for their config in the real home.
mkdir "$work/bin"
for t in argc jq yq; do ln -s "$(mise which "$t" 2>/dev/null || command -v "$t")" "$work/bin/$t"; done
r() { HOME=$work/home SKOGAI_CONFIG_DIR=$work/config PATH=$work/bin:$PATH "$cmd" "$@"; }

mkdir -p "$work/config/rules" "$work/home/.claude/rules" "$work/home/.codex" "$work/home/.gemini"
rules=$work/config/rules links=$work/home/.claude/rules
codex=$work/home/.codex/AGENTS.md gemini=$work/home/.gemini/GEMINI.md
printf -- '---\ndescription: Always on\n---\n- Do the & thing with \\n.\n' >"$rules/always.md"
printf -- '---\ndescription: Units\npaths: ["*.container"]\n---\nUnit text.\n' >"$rules/units.md"
printf '## A heading\n\nHeaded text.\n' >"$rules/headed.md"
printf '# mine\n<!-- other start -->\nkeep\n<!-- other end -->\n' >"$gemini"
cp "$gemini" "$work/gemini.before"
cp "$rules/headed.md" "$links/headed.md" # the same rule, delivered by hand before
printf 'my own\n' >"$links/own.md"

is "ls: description from frontmatter or heading" "$(r ls --json | jq -r .description | paste -sd ,)" "Always on,A heading,Units"
is "show prints the file" "$(r show units | tail -1)" "Unit text."
r check --strict >/dev/null
is "check --strict exits 3 before install" $? 3
is "dry run names the agents" "$(r install --dry-run | grep -c 'would update')" 3
is "dry run writes nothing" "$(
  cat "$gemini"
  ls "$links"
)" "$(
  cat "$work/gemini.before"
  printf 'headed.md\nown.md'
)"

r install >/dev/null
is "install exits 0" $? 0
is "claude: a link per rule" "$(readlink "$links/always.md" "$links/headed.md" "$links/units.md" | paste -sd ,)" "$rules/always.md,$rules/headed.md,$rules/units.md"
is "claude: other files are kept" "$(cat "$links/own.md")" "my own"
is "block: a missing file is made" "$(grep -c 'skogai:rules' "$codex")" 2
is "block: text is literal" "$(grep -cxF -- '- Do the & thing with \n.' "$codex")" 1
is "block: the description is the heading" "$(grep -cx '## Always on' "$codex")" 1
is "block: a rule with its own heading gets no second one" "$(grep -c 'A heading' "$codex")" 1
is "block: a rule for some files is a pointer" "$(grep -c 'Unit text' "$codex"),$(grep -cF "\`*.container\`: \`$rules/units.md\`" "$codex")" "0,1"
is "block: the rest of the file is first and unchanged" "$(head -n 4 "$gemini")" "$(cat "$work/gemini.before")"
is "agents that are not here get nothing" "$(ls "$work/home/.copilot" "$work/home/.pi" 2>/dev/null)" ""
r check --strict >/dev/null
is "check --strict passes after install" $? 0
is "install again changes nothing" "$(r install | grep -vc ': current$')" 0

printf 'after\n' >>"$gemini"
rm "$rules/units.md"
printf -- '- New text.\n' >>"$rules/always.md"
r install >/dev/null
is "update: the block is replaced in place" "$(grep -c 'skogai:rules start' "$gemini"),$(tail -1 "$gemini"),$(grep -c 'New text' "$gemini")" "1,after,1"
is "update: a removed rule's link goes" "$(find "$links" -mindepth 1 -printf '%f\n' | sort | paste -sd ,)" "always.md,headed.md,own.md"

rm "$links/always.md"
printf 'not the rule\n' >"$links/always.md"
r install >/dev/null
is "a different file with a rule's name is left alone" "$(cat "$links/always.md")" "not the rule"
printf '<!-- skogai:rules start -->\nbroken\n' >"$codex"
r install >/dev/null 2>&1
is "a broken block is refused" "$?,$(tail -1 "$codex")" "1,broken"
printf 'x\n' >"$codex"
printf -- '---\ndescription: a: b\n---\ntext\n' >"$rules/bad.md"
before=$(cat "$codex" "$gemini")
r install >/dev/null 2>&1
is "a rule that does not parse stops install before it writes" "$?,$(cat "$codex" "$gemini")" "1,$before"
rm "$rules/bad.md"
r show nope >/dev/null 2>&1
is "an unknown rule exits 2" $? 2

echo "$fails of $count failed"
((fails == 0))
