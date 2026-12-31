#!/bin/bash
printf '%s%s%s%s%s%s%s%s%s' \
  "timestamp: $(date -Iseconds)" '\n' \
  "agent: $SKOGAI_AGENT_NAME" '\n' \
  "home: $SKOGAI_AGENT_HOME" '\n' \
  "project: $(basename $PWD)" '\n' \
  "config: $SKOGAI_CONFIG_DIR"
