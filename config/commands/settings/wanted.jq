# The base and the tools' files of one agent, as {settings, hooks, absent, unknown}.
# Input: one {tool, here, settings} per file, where here is yes, no or unknown. $home fills in "$HOME/".

def fill: walk(if type == "string" then gsub("\\$HOME/"; $home + "/") else . end);
def settings_of: reduce .[].settings as $s ({}; . * $s) | del(.hooks);
def hooks_of:
    [.[] | .tool as $tool | .settings.hooks // {} | to_entries[] | .key as $event
     | .value[] | . as $group | .hooks[]
     | {$tool, $event, hook: .} + (if $group.matcher then {matcher: $group.matcher} else {} end)];

map(select(.here == "yes")) as $here
| map(select(.here == "unknown")) as $unknown
| {
    settings: ($here | settings_of),
    hooks: ($here | hooks_of),
    absent: (map(select(.here == "no")) | hooks_of),
    unknown: {settings: ($unknown | settings_of), hooks: ($unknown | hooks_of)}
  }
| fill
