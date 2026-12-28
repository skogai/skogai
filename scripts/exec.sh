#!/usr/bin/env bash

eval "$(skogcli config export-env --namespace skogai,uv,"$SKOGAI_AGENT_NAME",ansible)"
test=$SKOGAI_AGENT_NAME.env.$"${1}"
path=$(skogcli config get "$test" --raw)
echo "$path"
$path
