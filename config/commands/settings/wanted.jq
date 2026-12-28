# The base and the tools' files of one agent, as {settings, hooks, absent}.
# Input: one {tool, here, settings} per file. $home fills in "$HOME/".

def fill: walk(if type == "string" then gsub("\\$HOME/"; $home + "/") else . end);
def hooks_of:
    [.[] | .tool as $tool | .settings.hooks // {} | to_entries[] | .key as $event
     | .value[] | . as $group | .hooks[]
     | {$tool, $event, hook: .} + (if $group.matcher then {matcher: $group.matcher} else {} end)];

map(select(.here)) as $here
| {
    settings: (reduce $here[].settings as $s ({}; . * $s) | del(.hooks)),
    hooks: ($here | hooks_of),
    absent: (map(select(.here | not)) | hooks_of)
  }
| fill
