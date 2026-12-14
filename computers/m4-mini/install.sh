#!/bin/bash

# Mac mini M4 specific setup, run from install/macos.sh
set -e

MYPATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$MYPATH/../../install/common.sh"

brew install ollama
brew install --cask syncthing-app

# keep the ollama models on the external data drive
mkdir -p /Volumes/Data/Ollama/models
mkdir -p ~/.ollama
linkConfig /Volumes/Data/Ollama/models ~/.ollama/models

# expose ollama on the network for interactive shells as well
grep -q 'OLLAMA_HOST' ~/.variables 2>/dev/null || echo 'export OLLAMA_HOST=0.0.0.0' >>~/.variables

# run ollama as a launch agent (copied, launchd doesn't always follow symlinks at login)
chmod +x "$MYPATH"/services/ollama/ollama.sh
mkdir -p ~/Library/LaunchAgents
agent=~/Library/LaunchAgents/com.user.ollama.plist
plutil -insert ProgramArguments.0 -string "$MYPATH/services/ollama/ollama.sh" \
  -o "$agent" "$MYPATH/services/ollama/com.user.ollama.plist"
launchctl bootout "gui/$(id -u)/com.user.ollama" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$agent"
