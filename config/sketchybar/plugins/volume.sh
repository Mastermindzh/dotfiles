#!/bin/bash
# like polybar's pulseaudio module: click toggles mute, scrolling changes the volume
# shellcheck source=../vars.sh
source "$CONFIG_DIR/vars.sh"

case $SENDER in
mouse.clicked)
  osascript -e 'set volume output muted not (output muted of (get volume settings))'
  ;;
mouse.scrolled)
  [[ $SCROLL_DELTA -gt 0 ]] && step=5 || step=-5
  osascript -e "set volume output volume (output volume of (get volume settings)) + $step"
  ;;
esac

if [[ $SENDER == volume_change ]]; then
  volume=$INFO
else
  volume=$(osascript -e 'output volume of (get volume settings)')
fi

if [[ $(osascript -e 'output muted of (get volume settings)') == true ]]; then
  sketchybar --set "$NAME" icon="$(printf '\357\200\246')" icon.color="$DISABLED" label=muted label.color="$DISABLED"
elif [[ $volume =~ ^[0-9]+$ ]]; then
  sketchybar --set "$NAME" icon="$(printf '\357\200\250')" icon.color="$FOREGROUND" label="$volume%" label.color="$FOREGROUND"
else
  # outputs without volume control (hdmi, nomachine) return "missing value"
  sketchybar --set "$NAME" icon="$(printf '\357\200\250')" icon.color="$FOREGROUND" label="-" label.color="$FOREGROUND"
fi
