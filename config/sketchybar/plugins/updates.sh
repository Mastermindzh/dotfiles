#!/bin/bash
# i3: checkupdates
# shellcheck source=../vars.sh
source "$CONFIG_DIR/vars.sh"
sketchybar --set "$NAME" label="$(brew outdated --quiet 2>/dev/null | wc -l | tr -d ' ')"
