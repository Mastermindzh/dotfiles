#!/bin/bash
# i3: rofi -show window. Lists the windows on all workspaces and focuses the chosen one.

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

windows=$(aerospace list-windows --all --format '%{window-id}|%{workspace}: %{app-name} - %{window-title}')
[[ -n $windows ]] || exit 0

index=$(cut -d '|' -f 2- <<<"$windows" | choose -i -a -u -c a277ff -p 'window')
[[ $index =~ ^[0-9]+$ ]] || exit 0

id=$(sed -n "$((index + 1))p" <<<"$windows" | cut -d '|' -f 1)
# the 'switch' mode tells no-focus-steal.sh this workspace change is intended
aerospace mode switch
aerospace focus --window-id "$id"
aerospace mode main
