#!/bin/bash
# shared with polybar, the config dir is a symlink into the repo so ../.. is the repo root
read -r icon temp < <("$(cd -P "$CONFIG_DIR/../.." && pwd)/scripts/weather.sh")
sketchybar --set "$NAME" icon="$icon" label="${temp:--}"
