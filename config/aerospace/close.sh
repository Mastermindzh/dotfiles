#!/bin/bash
# i3: kill. kitty windows have no close button (hide_window_decorations), aerospace's close needs one,
# so those are closed through kitty's remote control socket (config/kitty/macos.conf).

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

user=${USER:-$(id -un)}
read -r app pid < <(aerospace list-windows --focused --format '%{app-bundle-id} %{app-pid}')

if [[ $app == net.kovidgoyal.kitty && -S /tmp/kitty-$user-$pid ]]; then
  kitten @ --to "unix:/tmp/kitty-$user-$pid" close-window --match state:focused_os_window
else
  aerospace close
fi
