#!/bin/bash
# i3: exec kitty. A new kitty window on the current workspace, --single-instance reuses the running kitty.
cd ~ || exit
exec /Applications/kitty.app/Contents/MacOS/kitty --single-instance "$@"
