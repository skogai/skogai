# Three-way merge of a settings file. Input: what wanted.jq made. $live: the file now.
# $before: what the hub said last time. $force: "" or anything.
# Output: {name, settings, wanted, changes: [{action: set|remove|yours, what, value, base}]}

# Every value that is not an object, as {path, value}. An array is one value.
def leaves: . as $doc | [paths(type != "object") | select(all(.[]; type == "string")) | {path: ., value: (. as $p | $doc | getpath($p))}];
def at($p): try getpath($p) catch null;
def prune($p): if ($p | length) > 0 and at($p) == {} then delpaths([$p]) | prune($p[:-1]) else . end;

# The same hook, whatever its timeout says.
def id: [.event, .matcher // "", .hook.command, .hook.args // []];
def flat_hooks: [(.hooks // {}) | to_entries[] | .key as $event | .value[] | . as $group | .hooks[] | {event: $event, matcher: $group.matcher, hook: .} | id];
# Not named $id: a parameter $id also redefines the filter id.
def drop_hook($gone):
    .hooks[$gone[0]] |= (map(. as $group | .hooks |= map(select(({event: $gone[0], matcher: $group.matcher, hook: .} | id) != $gone))) | map(select(.hooks != [])))
    | if .hooks[$gone[0]] == [] then del(.hooks[$gone[0]]) else . end;
def add_hook($h): .hooks[$h.event] += [(if $h.matcher then {matcher: $h.matcher} else {} end) + {hooks: [$h.hook]}];
def name: "hook \(.tool) \(.event)\(if .matcher then " (\(.matcher))" else "" end)";

($live | flat_hooks) as $has
| ($before.settings // {}) as $was
| ($before.hooks // []) as $had

# A tool whose test could not run: keep what it already has here, add nothing.
| .unknown as $unknown
| .settings = reduce ($unknown.settings | leaves[]) as $u (.settings;
    if at($u.path) == null and (($live | at($u.path)) != null or ($was | at($u.path)) != null) then setpath($u.path; $u.value) else . end)
| .hooks += [$unknown.hooks[] | select(id as $id | any($has[], ($had[] | id); . == $id))]

| . as $wanted
| ($wanted.hooks | map(id)) as $ids

# Values the hub names.
| reduce ($wanted.settings | leaves[]) as $new ({settings: $live, changes: []};
    (.settings | at($new.path)) as $now
    | ($was | at($new.path)) as $old
    | {what: ($new.path | join(".")), value: $now, base: $new.value} as $change
    | if $now == $new.value then .
      elif $now == $old or $force != "" then
          .settings |= setpath($new.path; $new.value) | .changes += [{action: "set"} + $change]
      else .changes += [{action: "yours"} + $change] end)

# Values the hub no longer names, and that are still what it said.
| reduce ($was | leaves[]) as $old (.;
    if ($wanted.settings | at($old.path)) == null and (.settings | at($old.path)) == $old.value then
        .settings |= (delpaths([$old.path]) | prune($old.path[:-1]))
        | .changes += [{action: "remove", what: ($old.path | join(".")), value: $old.value, base: null}]
    else . end)

# Hooks of the tools that are here.
| reduce $wanted.hooks[] as $h (.;
    ($h | id) as $id
    | if any($has[]; . == $id) then .
      elif $force == "" and any($had[]; id == $id) then
          .changes += [{action: "yours", what: ($h | name), value: null, base: $h.hook.command}]
      else .settings |= add_hook($h) | .changes += [{action: "set", what: ($h | name), value: null, base: $h.hook.command}] end)

# Hooks of the tools that are not, and hooks the hub no longer has.
| reduce ($wanted.absent + $had | unique_by(id)[]) as $h (.;
    ($h | id) as $id
    | if any($has[]; . == $id) and all($ids[]; . != $id) then
          .settings |= drop_hook($id) | .changes += [{action: "remove", what: ($h | name), value: $h.hook.command, base: null}]
      else . end)

| {$name} + . + {wanted: ($wanted | {settings, hooks})}
