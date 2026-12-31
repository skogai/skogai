#!/bin/bash
# Custom script for SkogCLI
cd /home/skogix/skogai/docs/lore/ || exit
skogcli config get notation | aichat --role amys-blog -- "$*"
