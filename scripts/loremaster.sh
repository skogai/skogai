#!/bin/bash
# Custom script for SkogCLI

cd "$PWD" || exit
aichat --agent loremaster --agent-variable agent "${SKOGAI_AGENT_NAME}" "$@"
