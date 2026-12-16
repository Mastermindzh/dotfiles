#!/bin/bash
# tidal-hifi's api, same as i3/scripts/tidal-cli.sh
# shellcheck source=../vars.sh
source "$CONFIG_DIR/vars.sh"
api="http://localhost:47836"

case $SENDER in
mouse.clicked)
  if [[ $BUTTON == right ]]; then
    curl -s "$api/current" | jq -r '.url' | pbcopy
  else
    curl -s -o /dev/null "$api/playpause"
  fi
  ;;
mouse.scrolled)
  if [[ $SCROLL_DELTA -gt 0 ]]; then
    curl -s -o /dev/null "$api/next"
  else
    curl -s -o /dev/null "$api/previous"
  fi
  ;;
esac

info=$(curl -s --max-time 1 "$api/current" | jq -r '"\(.title) - \(.artists)"' 2>/dev/null)
if [[ ${#info} -le 3 ]]; then
  info="No music info available"
elif [[ ${#info} -gt 45 ]]; then
  info="${info:0:45}..."
fi

sketchybar --set "$NAME" label="$info"
