#!/bin/bash

skogcli config get $."$1" --raw | tr '[:upper:]' '[:lower:]' | skogparse | jq -r '.type'
# skogcli config get $."$1" --raw | $SKOGPARSE --execute | jq -r '.type.value'
# skogcli config get $."$1" --raw | $SKOGPARSE --execute | jq -r '.type' | jq '.'
