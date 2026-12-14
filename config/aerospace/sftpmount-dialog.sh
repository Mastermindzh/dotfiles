#!/bin/bash
# AeroSpace binding: ask for an sftp location and mount it with sftpmount (bash/macos.sh)

export PATH="/usr/local/bin:/opt/homebrew/bin:$PATH"
# reuse the ssh-agent that keychain started in the shell, so key passphrases aren't needed again
source ~/.keychain/"$(uname -n)"-sh 2>/dev/null
source ~/.macos-aliases

remote=$(osascript -e 'tell application "System Events"
  activate
  text returned of (display dialog "Mount over sftp (user@host[:/path] or ~/.ssh/config host):" default answer "" with title "sftpmount")
end tell') || exit 0
[[ -n "$remote" ]] || exit 0

if ! output=$(sftpmount "$remote" 2>&1); then
  osascript -e 'on run argv' \
    -e 'tell application "System Events" to display alert "sftpmount failed" message (item 1 of argv)' \
    -e 'end run' "$output"
fi
