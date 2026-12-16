#!/bin/bash
# polybar's temperature module, apple silicon has no sysfs so the cpu temperature comes from macmon
# shellcheck source=../vars.sh
source "$CONFIG_DIR/vars.sh"

temp=$(macmon pipe -s 1 -i 500 2>/dev/null | jq -r '.temp.cpu_temp_avg | round' 2>/dev/null)
if [[ ! $temp =~ ^[0-9]+$ ]]; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

# polybar: warn-temperature = 80
color="$FOREGROUND"
((temp >= 80)) && color="$ALERT"

sketchybar --set "$NAME" drawing=on label="${temp}°C" label.color="$color"
