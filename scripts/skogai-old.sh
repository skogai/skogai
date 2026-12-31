#!/usr/bin/env bash

# Get parent Argcfile path
parent_argcfile() {
  (argc --argc-script-path) || echo ""
}

# @cmd Parameter example
# @arg args~ Capture all remaining args
param() {
  argc --argc-run /home/skogix/skogai/tools/tools/all.sh main "$argc_args"
}

# @cmd
# @arg command
mcp() {
  echo "
Start MCP Bridge server...
Active Agents: claude
Merge MCP tools into functions.json
Build bin/claude_execute_command
Build bin/claude_fs_cat
Build bin/claude_fs_ls
Build bin/claude_fs_mkdir
Build bin/claude_fs_patch
Build bin/claude_fs_rm
Build bin/claude_fs_write
Build bin/claude_get_current_time
Build bin/claude_date_utils
  "

}

# @cmd
memory() {
  :
}

# @cmd
# @arg memory
memory::search() {
  basic-memory tool search-notes "$argc_memory"
}

# @cmd
# @arg memory
memory::read() {
  basic-memory tool read-note "$argc_memory"
}

# @cmd
service() {
  :
}

# @cmd high security no hackers allowed
# @arg command
# @env SKOGIXISBEST![ABSOLUFUCKINGLUTELY]

admin() {
  sudo skogcli script run skogai-admin "$@"
}

# @cmd passthrough to another skogai wrapper for systemctl
# @arg command
service::systemctl() {
  skogcli script run skogai-service "$@"
}

# @cmd
# @arg command
service::daemon-reload() {
  systemctl --user daemon-reload
}

# @cmd systemctl status
# @arg command
service::status() {
  systemctl --user status
}

# @cmd
service::claude() {
  :
}

# @cmd
service::claude::help-me-edit-these() {
  echo "this is skogcli script:"
  skogcli script
}

_parent_argcfile() {
  (argc --argc-script-path) || echo ""
}

# @cmd test-import
test-import() {
  local parent=$(_parent_argcfile)
  echo "$parent"
  argc --argc-run $parent "$@"
  # if [[ -n "$parent" ]]; then
  #   argc --argc-run "$parent" "${argc_args[@]}"
  # else
  #   echo "No parent Argcfile found - base case reached"
  # fi
}

# Helper function for completion
_choice_skogix_args() {
  if [[ "$ARGC_COMPGEN" -eq 1 ]]; then
    local parent=$(_parent_argcfile)
    echo "$parent"
    # if [[ -n "$parent" ]]; then
    #   args=("${argc__positionals[@]}")
    #   args[-1]="$ARGC_LAST_ARG"
    #   argc --argc-compgen generic "$parent" "$1" "$1" "${args[@]}"
    # fi
  else
    :
  fi
}

# @cmd Display system information
# @option --format[=text|json] Output format
info() {
  local format="${argc_format}"

  if [[ "$format" == "json" ]]; then
    echo '{"tool": "my-skogai-script", "version": "1.0.0"}'
  else
    echo "My SkogAI Script v1.0.0"
  fi
}

# @cmd Calculate age from birth year
# @arg birth_year! Birth year
# @option --current-year=2025 Current year
age() {
  local birth_year="${argc_birth_year}"
  local current_year="${argc_current_year}"

  # Calculate age using skogparse
  local age_expr="[@subtract:\"$current_year\":\"$birth_year\"]"
  local result=$(echo "$age_expr" | $SKOGPARSE --execute | jq -r '.value')

  echo "Age: $result"
}

# @cmd Greet someone
# @arg name! Person to greet
# @flag --formal Use formal greeting
greet() {
  local name="${argc_name}"
  local formal="${argc_formal}"

  if [[ "$formal" -eq 1 ]]; then
    echo "Good day, $name. It's a pleasure to make your acquaintance."
  else
    echo "Hey there, $name! What's up?"
  fi
}

eval "$(argc --argc-eval "$0" "$@")"
