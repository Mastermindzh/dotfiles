#!/bin/bash
# i3 smart_gaps: a lone tiling window on the focused workspace fills the screen without gaps.
# AeroSpace has no option for it, so this listens to its events and uses `fullscreen --no-outer-gaps`.

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

# only one listener (aerospace runs this on startup)
pkill -f 'aerospace subscribe focus-changed' 2>/dev/null

# windows fullscreened by this script, so a manual fullscreen ($mod+f) is left alone
auto=" "

update() {
  local windows count id fullscreen
  windows=$(aerospace list-windows --workspace focused --format '%{window-id} %{window-layout} %{window-is-fullscreen}' | grep -v ' floating ')
  count=$(grep -c . <<<"$windows")

  if [[ $count -eq 1 ]]; then
    read -r id _ fullscreen <<<"$windows"
    if [[ $fullscreen != true ]]; then
      aerospace fullscreen on --no-outer-gaps --window-id "$id" && auto="$auto$id "
    fi
  else
    while read -r id _ fullscreen; do
      if [[ $fullscreen == true && $auto == *" $id "* ]]; then
        aerospace fullscreen off --window-id "$id"
        auto="${auto/ $id / }"
      fi
    done <<<"$windows"
  fi
}

# macOS Bash 3.2 only accepts integer read timeouts. Let zsh wait for 100 ms of quiet.
aerospace subscribe focus-changed focused-workspace-changed window-detected |
  /bin/zsh -fc 'while read -r event; do
    while read -rt 0.1 event; do :; done
    print update
  done' | while read -r _; do
  update
done
