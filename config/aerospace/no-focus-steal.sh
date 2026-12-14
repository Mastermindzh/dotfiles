#!/bin/bash
# i3 focus_on_window_activation: an app activating a window (or macOS refocusing an app when a
# workspace empties) doesn't drag you to another workspace. AeroSpace always follows focus, so
# this switches back. The workspace bindings run inside the 'switch' mode, those are always allowed.
# A new window that caused the jump (e.g. Little Zen opening on Zen's workspace) is pulled back with you.

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

# only one listener (aerospace runs this on startup)
pkill -f 'aerospace subscribe --no-send-initial mode-changed' 2>/dev/null

current=$(aerospace list-workspaces --focused)
switch_at=-10
bounced=
bounced_at=-10
detected=
detected_ws=
detected_at=-10

pull_back() {
  aerospace move-node-to-workspace --window-id "$1" "$current"
  aerospace focus --window-id "$1"
  detected=
}

monitor_of() {
  local monitor
  monitor=$(aerospace list-workspaces --monitor all --format '%{workspace} %{monitor-id}' | awk -v ws="$1" '$1 == ws { print $2 }')
  # an empty workspace you left no longer exists, count it as the focused monitor
  [[ -n $monitor ]] || monitor=$(aerospace list-monitors --focused --format '%{monitor-id}')
  echo "$monitor"
}

# events don't arrive in order: 'mode main' often comes before the workspace change,
# and a new window can be detected before or after the jump. Hence the timestamps.
aerospace subscribe --no-send-initial mode-changed focused-workspace-changed window-detected | while read -r event; do
  if [[ $event =~ \"mode\":\"switch\" ]]; then
    switch_at=$SECONDS
  elif [[ $event =~ \"windowId\":([0-9]+) ]]; then
    detected=${BASH_REMATCH[1]}
    detected_at=$SECONDS
    [[ $event =~ \"workspace\":\"([^\"]*)\" ]] && detected_ws=${BASH_REMATCH[1]}
    if [[ $detected_ws == "$bounced" ]] && ((SECONDS - bounced_at <= 2)); then
      pull_back "$detected"
    fi
  elif [[ $event =~ \"workspace\":\"([^\"]*)\" ]]; then
    workspace=${BASH_REMATCH[1]}
    # another monitor means focus moved between monitors, which is fine
    if ((SECONDS - switch_at <= 1)) || [[ $workspace == "$current" ]] ||
      [[ $(monitor_of "$workspace") != "$(monitor_of "$current")" ]]; then
      switch_at=-10
      current=$workspace
    else
      bounced=$workspace
      bounced_at=$SECONDS
      aerospace workspace "$current"
      if [[ -n $detected && $detected_ws == "$workspace" ]] && ((SECONDS - detected_at <= 2)); then
        pull_back "$detected"
      fi
    fi
  fi
done
