#!/bin/bash
# shellcheck source=../vars.sh
source "$CONFIG_DIR/vars.sh"

mode=$(aerospace list-modes --current)
case $mode in
# switch only lasts for the duration of a workspace binding
main | switch) sketchybar --set "$NAME" drawing=off ;;
power) sketchybar --set "$NAME" drawing=on label="Exit (L)ogout, (R)eboot, (S)hutdown" ;;
*) sketchybar --set "$NAME" drawing=on label="$mode" ;;
esac
