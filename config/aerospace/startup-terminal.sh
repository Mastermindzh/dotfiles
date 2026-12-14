#!/bin/bash
# i3: exec i3-msg 'workspace 2; exec kitty' && i3-msg 'workspace 1'
# Opens a kitty window on workspace 2 at login, you stay on workspace 1.

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

windows() {
  aerospace list-windows --monitor all --app-bundle-id net.kovidgoyal.kitty --format '%{window-id}'
}

[[ -n $(windows) ]] && exit 0
/bin/bash ~/.config/aerospace/terminal.sh >/dev/null 2>&1 &

for _ in {1..50}; do
  id=$(windows | head -n 1)
  [[ -n $id ]] && break
  sleep 0.2
done

[[ -n $id ]] && aerospace move-node-to-workspace --window-id "$id" 2
