#!/bin/bash
# i3: rofi -show drun. Like on linux, launching an app that's already running opens a new
# window on the current workspace instead of jumping to the existing one.

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

apps=$(find /Applications /Applications/Utilities /System/Applications /System/Applications/Utilities ~/Applications \
  -maxdepth 1 -name '*.app' 2>/dev/null)
name=$(sed -E 's|.*/||; s|\.app$||' <<<"$apps" | sort -uf | choose -a -u -c a277ff -p 'run')
[[ -n $name ]] || exit 0

app=$(grep -m 1 -F "/$name.app" <<<"$apps")
# kitty opens new windows in its running instance itself
[[ $name == kitty ]] && exec /bin/bash ~/.config/aerospace/terminal.sh
id=$(defaults read "$app/Contents/Info" CFBundleIdentifier 2>/dev/null)

# apple's own apps don't like a second instance (finder, system settings, ...)
if [[ $id != com.apple.* ]] && pgrep -qf "^$app/Contents/MacOS/"; then
  # electron/chromium/firefox apps hand this over to the running instance
  open -n -a "$app" --args --new-window
else
  open -a "$app"
fi
