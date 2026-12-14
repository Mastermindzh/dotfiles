#!/bin/bash
# Set a random wallpaper from ~/Pictures/wallpapers on every display (i3: feh --bg-fill ... | shuf)

wallpaper=$(find -L ~/Pictures/wallpapers -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.heic' \) | sort -R | head -n 1)
[[ -n "$wallpaper" ]] || exit 1

osascript - "$wallpaper" <<'EOF'
on run argv
  tell application "System Events" to tell every desktop to set picture to (item 1 of argv)
end run
EOF
