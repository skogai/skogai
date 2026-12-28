#!/bin/bash
# Custom script for SkogCLI
skogcli config get "$.$1" --raw >/tmp/skogparse.txt
cat /tmp/skogparse.txt | "$SKOGPARSE" --execute
