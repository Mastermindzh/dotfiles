#!/bin/bash
# like i3: the focused workspace is highlighted, empty ones aren't shown
# shellcheck source=../vars.sh
source "$CONFIG_DIR/vars.sh"

focused=$(aerospace list-workspaces --focused)
occupied=" $(aerospace list-workspaces --monitor all --empty no | tr '\n' ' ') "

args=()
for ws in $WORKSPACES; do
  if [[ $ws == "$focused" ]]; then
    args+=(--set "space.$ws" drawing=on background.drawing=on icon.color="$ACCENT" label.color="$ACCENT")
  elif [[ $occupied == *" $ws "* ]]; then
    args+=(--set "space.$ws" drawing=on background.drawing=off icon.color="$FOREGROUND" label.color="$FOREGROUND")
  else
    args+=(--set "space.$ws" drawing=off)
  fi
done

sketchybar "${args[@]}"
