#!/bin/bash
# font awesome battery icons (octal for bash 3.2)
batt=$(pmset -g batt)
percentage=$(grep -Eo '[0-9]+%' <<<"$batt")

# desktops (mac mini) have no battery
if [[ -z $percentage ]]; then
  sketchybar --set "$NAME" drawing=off --set "separator.$NAME" drawing=off
  exit 0
fi

remaining=$(grep -Eo '[0-9]+:[0-9]+ remaining' <<<"$batt" | cut -d' ' -f1)
label="$percentage${remaining:+ ($remaining)}"

level=${percentage%\%}
if grep -q 'AC Power' <<<"$batt"; then
  icon='\357\203\247'
elif ((level > 87)); then
  icon='\357\211\200'
elif ((level > 62)); then
  icon='\357\211\201'
elif ((level > 37)); then
  icon='\357\211\202'
elif ((level > 12)); then
  icon='\357\211\203'
else
  icon='\357\211\204'
fi

sketchybar --set "$NAME" icon="$(printf '%b' "$icon")" label="$label"
