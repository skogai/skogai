#!/bin/bash
# Generate .skogai.env from skogcli config for current project
echo "# generated: $(date -Iseconds)" > .skogai.env
skogcli config export-env --namespace skogai,claude >> .skogai.env
