#!/bin/bash
# hovering the apple/tray item hides the bar to reveal the macOS menu bar underneath,
# menubar-watch.js shows it again once the mouse leaves the top and no menu is open
# shellcheck source=../vars.sh
source "$CONFIG_DIR/vars.sh"

pgrep -qf menubar-watch.js && exit 0
sketchybar --bar hidden=on
(osascript -l JavaScript "$CONFIG_DIR/plugins/menubar-watch.js"; sketchybar --bar hidden=off) &
