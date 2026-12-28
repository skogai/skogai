#!/bin/bash
# Custom script for SkogCLI
eval "$(skogcli config export-env --namespace skogai,claude)"
/mnt/warez/projects/skogsmol/.venv/bin/smolagent --api-base "$OPENAI_API_BASE" --api-key "$OPENAI_API_KEY"
