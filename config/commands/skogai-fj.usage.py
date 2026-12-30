#!/usr/bin/env python3
"""Write the completion spec of `skogai fj` from fj's own help.

skogai-fj.usage.kdl has the first level and is read at every TAB on any skogai command.
skogai-fj.usage.d/<command>.kdl has the rest and is mounted only below `skogai fj <command>`:
all of it in one file made every TAB more than twice as slow.

  config/commands/skogai-fj.usage.py           write it; do this after fj was upgraded
  config/commands/skogai-fj.usage.py --check   exit 1 when they no longer match the installed fj

fj has no machine-readable spec, so this reads `fj <command> -h` for every command.
"""

import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

OUT = Path(__file__).with_suffix(".kdl")
PARTS = Path(__file__).with_suffix(".d")
MARK = "// Generated from fj's help by skogai-fj.usage.py; do not edit."
# Every command repeats these; the spec has them once per level. They cannot be global on
# `fj` itself: usage would pass them on to the mount, as `skogai -H <host> fj __spec …`.
GLOBAL = {"--host", "--cwd", "--style"}
READ = set(
    "activity assignees body browse comments commits completion contents diff files followers "
    "following list members orgs readme repos search star-status status tasks templates "
    "verify version view watch-status whoami".split()
)
DESTRUCTIVE = {"delete", "rm"}


def quote(text):
    return '"' + text.replace("\\", "\\\\").replace('"', '\\"') + '"'


def read_help(path):
    """(about, usage line, {section: [[term, help], ...]}) of one command."""
    run = subprocess.run(["fj", *path, "-h"], capture_output=True, text=True, check=True)
    about, usage, sections, rows = "", "", {}, None
    for line in run.stdout.splitlines():
        if head := re.match(r"(Commands|Arguments|Options):$", line):
            rows = sections.setdefault(head[1], [])
        elif line.startswith("Usage:"):
            usage = line
        elif rows is None:
            about = about or line.strip()
        elif re.match(r" {2,6}\S", line):
            # `term  help`; an option without a short name is indented further.
            term, _, text = line.strip().partition("  ")
            rows.append([term.strip(), text.strip()])
        elif line.strip() and rows:
            # Help that did not fit beside its term.
            rows[-1][1] = (rows[-1][1] + " " + line.strip()).strip()
    return about, usage, sections


def effect(path, usage):
    if path[-1] in DESTRUCTIVE:
        return "destructive"
    # Under `view` everything reads; a bare group only prints its help.
    if "edit" not in path and (path[-1] in READ or "view" in path):
        return "read"
    return "read" if usage.endswith(" <COMMAND>") else "write"


def kind(path, name):
    """What completes a value: a path type, a `skogai-fj __complete` kind, or none."""
    cmd = " ".join(path)
    top = path[0] if path else ""
    group = path[:-1]
    if name in {"CWD", "BODY_FILE", "IDENTITY_FILE", "KEYFILE", "AVATAR", "ATTACH", "OUTPUT", "KEY"}:
        return "dir" if name == "CWD" else "file"
    if name == "PATH":
        return "file" if top == "release" else "dir"
    if name == "HOST":
        return "hosts"
    if name == "REMOTE":
        return "none" if path[-1] == "create" and "repo" in path else "remotes"
    if name in {"BRANCH", "BASE", "DEFAULT_BRANCH", "REF"}:
        return "branches"
    if name == "REPO":
        if cmd in {"repo create", "repo migrate", "org repo create"}:
            return "none"
        return "org-repos" if group == ["org", "team", "repo"] else "repos"
    if name == "NAME" and cmd in {"repo view", "repo readme", "repo browse", "release browse"}:
        return "repos"
    if name in {"ISSUE", "PR", "TARGET"} or (name == "ID" and top in {"issue", "pr"}):
        return "prs" if top == "pr" and name != "TARGET" else "issues"
    if name in {"USER", "USERS", "REVIEWERS", "CREATOR", "ASSIGNEE"}:
        return "users"
    if name == "ORG" or (name == "NAME" and group == ["org"] and path[-1] != "create"):
        return "orgs"
    if name == "TEAM" or (name == "NAME" and group == ["org", "team"] and path[-1] != "create"):
        return "teams"
    if name == "LABEL" or (name == "NAME" and cmd == "org label edit"):
        return "org-labels"
    if name == "RELEASE" or (name == "NAME" and group == ["release"] and path[-1] != "create"):
        return "releases"
    if name == "TAG" or (name == "NAME" and group == ["tag"] and path[-1] != "create"):
        return "tags"
    if name in {"MILESTONE", "MILESTONES", "NEW_MILESTONE"} or (
        name == "TITLE" and group == ["milestone"] and path[-1] in {"view", "edit", "delete"}
    ):
        return "milestones"
    if name == "PAGE" and top == "wiki" and path[-1] in {"view", "browse"}:
        return "wiki-pages"
    return "none"


def live(how):
    # Completion runs this in a plain shell, so go through skogai to find it.
    run = f"skogai fj __complete {how} -- {{{{ words | shell_join }}}}"
    return f"complete run={quote(run)} descriptions=#true"


def values(path, name, text, beside_subcommands=False):
    if found := re.search(r"\[possible values: ([^]]+)\]", text):
        return "choices " + " ".join(quote(v) for v in found[1].split(", "))
    how = kind(path, name)
    if how in {"none", "file", "dir"}:
        return f"complete type={quote(how)}"
    # `+`: finding nothing must not take the subcommands away with it.
    return live(how + "+" if beside_subcommands else how)


def describe(text):
    text = re.sub(r"\s*\[possible values: [^]]+\]", "", text).strip()
    return f" help={quote(text)}" if text else ""


def flag_names(term):
    return re.findall(r"(?<!\S)--?[A-Za-z][\w-]*", term)


def flag(path, term, text, extra=""):
    head = f"flag {quote(' '.join(flag_names(term)))}{extra}{describe(text)}"
    value = re.search(r"\[<(\w+)>\]|<(\w+)>", term)
    if not value:
        return [head]
    name = value[1] or value[2]
    shape = f"[{name.lower()}]" if value[1] else f"<{name.lower()}>"
    return [head + " {", f"    arg {quote(shape)} {{", f"        {values(path, name, text)}", "    }", "}"]


def arg_name(term):
    return re.search(r"\w+(?=[\]>](?:\.\.\.)?$)", term)[0]


def arg(path, term, text, beside_subcommands=False):
    name = arg_name(term)
    open_, close = ("<", ">") if term.startswith("<") else ("[", "]")
    var = " var=#true" if term.endswith("...") else ""
    return [
        f"arg {quote(open_ + name.lower() + close)}{var}{describe(text)} {{",
        f"    {values(path, name, text, beside_subcommands)}",
        "}",
    ]


def after_value(path, subs, options):
    """What lets `issue edit 1 labels --add x` complete.

    usage looks for subcommands only until the first value, so past it the subcommand is a
    value of the parent, and its flags and values have to be the parent's too.
    """
    out, kinds = [], []
    seen = {name for term, _ in options for name in flag_names(term)}
    for sub, _ in subs:
        _, _, sections = read_help([*path, sub])
        for term, text in sections.get("Options", []):
            names = set(flag_names(term))
            if names & (GLOBAL | {"--help"}) or names & seen:
                continue
            seen |= names
            out += flag([*path, sub], term, text)
        for term, _ in sections.get("Arguments", []):
            how = kind([*path, sub], arg_name(term))
            if how not in {"none", "file", "dir"}:
                kinds.append(f"{sub}={how}")
    out += ['arg "[command]" {', '    complete type="none"', "}"]
    rest = live("after:" + ",".join(kinds) + "+") if kinds else 'complete type="none"'
    return [*out, 'arg "[args]..." var=#true {', "    " + rest, "}"]


def command(path, about=""):
    """The lines of one command: (its own `cmd` line, its flags and values, its subcommands)."""
    own, usage, sections = read_help(path)
    body = []
    for term, text in sections.get("Options", []):
        if "--help" not in term and not GLOBAL & set(flag_names(term)):
            body += flag(path, term, text)
    subs = [row for row in sections.get("Commands", []) if row[0] != "help"]
    for term, text in sections.get("Arguments", []):
        body += arg(path, term, text, bool(subs))
    if subs and "Arguments" in sections:
        body += after_value(path, subs, sections.get("Options", []))
    # Many of fj's groups carry no description; say what is in them.
    about = about or (own if not own.startswith("Usage") else "")
    about = about or ", ".join(name for name, _ in subs)
    head = f"cmd {quote(path[-1])}{describe(about)}"
    below = [line for name, text in subs for line in block(*command([*path, name], text))]
    return head, effect(path, usage), body, below


def block(head, does, body, below):
    head += f" effect={does}"
    lines = ["    " + line for line in body + below]
    return [head + " {", *lines, "}"] if lines else [head]


def main():
    _, _, sections = read_help([])
    names = [name for name, _ in sections["Commands"] if name != "help"]
    with ThreadPoolExecutor() as pool:
        commands = list(pool.map(lambda name: command([name]), names))
    shared = [row for row in sections["Options"] if GLOBAL & set(flag_names(row[0]))]
    everywhere = [line for row in shared for line in flag([], *row, " global=#true")]
    top, files = [line for row in shared for line in flag([], *row)], {}
    for name, (head, does, body, below) in zip(names, commands):
        if below:
            files[PARTS / f"{name}.kdl"] = [MARK, *everywhere, *below]
            # The first level has to answer for what it does not show.
            found = set(re.findall(r" effect=(\w+)", "\n".join(below)))
            does = next(e for e in ("destructive", "write", "read") if e in found)
            below = [f"mount run={quote(f'skogai fj __spec {name}')}"]
        else:
            body = everywhere + body
        top += block(head, does, body, below)
    files[OUT] = [
        MARK,
        'cmd "fj" help="The Forgejo CLI (fj) on git.skogai.se, logged in with the token from fnox" effect=write {',
        '    long_help "Passes its arguments to fj with git.skogai.se as the host; -H <host> picks another. '
        'Stores SKOGAI_GIT_TOKEN from fnox in fj when it has no token yet."',
        '    cmd "login" help="Store the fnox token in fj again, after it was rotated" effect=write',
        *("    " + line for line in top),
        "}",
    ]
    files = {path: "\n".join(lines) + "\n" for path, lines in files.items()}
    if sys.argv[1:] == ["--check"]:
        have = {path: path.read_text() for path in [OUT, *PARTS.glob("*.kdl")] if path.exists()}
        if have != files:
            sys.exit(f"the spec does not match the installed fj; run {Path(__file__).name}")
    elif sys.argv[1:]:
        sys.exit(__doc__)
    else:
        PARTS.mkdir(exist_ok=True)
        # A command that fj dropped leaves its part behind, and --check would fail on it.
        for path in set(PARTS.glob("*.kdl")) - set(files):
            path.unlink()
        for path, text in files.items():
            path.write_text(text)


main()
