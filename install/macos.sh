#!/bin/bash

# macOS installer, run through ../install.sh
# Installs (almost) everything through Homebrew and links the shared configs (install/common.sh).
# Note: macOS ships bash 3.2, keep this script compatible with it.

# =======================================
# Script setup
# =======================================

set -e
set -o pipefail

# Absolute path to the repo root, so symlink targets are correct regardless of the caller's working directory.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$SCRIPT_DIR"/install/common.sh

# brew install only adds missing packages, upgrading stays a separate step (`update` alias)
export HOMEBREW_NO_INSTALL_UPGRADE=1

# =======================================
# Helper functions
# =======================================

# load brew into the current shell, returns 1 when brew isn't installed
function loadHomebrew {
  local brew_bin
  for brew_bin in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [[ -x "$brew_bin" ]]; then
      eval "$("$brew_bin" shellenv)"
      return 0
    fi
  done
  return 1
}

# third party taps (user/tap/name) need to be tapped and trusted before brew will load them
function trustTaps {
  local pkg tap
  for pkg in $(fileToList "$1"); do
    if [[ "$pkg" == */*/* ]]; then
      tap="${pkg%/*}"
      brew tap "$tap"
      # older Homebrew versions don't have (or need) the trust command
      brew trust --tap "$tap" 2>/dev/null || true
    fi
  done
}

# writes a default only when it differs from the current value, sets DEFAULTS_CHANGED=1 when it did
# usage: setDefault <domain> <key> <-bool|-string|...> <value>
DEFAULTS_CHANGED=0
function setDefault {
  local domain="$1" key="$2" type="$3" value="$4" expected="$4" current
  # defaults read prints booleans as 1/0
  if [[ "$type" == "-bool" ]]; then
    case "$value" in true | yes | 1) expected=1 ;; *) expected=0 ;; esac
  fi
  if current="$(defaults read "$domain" "$key" 2>/dev/null)" && [[ "$current" == "$expected" ]]; then
    return 0
  fi
  defaults write "$domain" "$key" "$type" "$value"
  DEFAULTS_CHANGED=1
}

# disables a symbolic hotkey (system keyboard shortcut) when it isn't disabled yet, sets DEFAULTS_CHANGED=1 when it did
function disableSymbolicHotkey {
  if [[ "$(defaults export com.apple.symbolichotkeys - 2>/dev/null |
    plutil -extract "AppleSymbolicHotKeys.$1.enabled" raw -o - - 2>/dev/null)" == "false" ]]; then
    return 0
  fi
  defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add "$1" '<dict><key>enabled</key><false/></dict>'
  DEFAULTS_CHANGED=1
}

# =======================================
# Installation functions
# =======================================

# install homebrew (and the xcode command line tools) when missing
function install_homebrew {
  if ! loadHomebrew; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    loadHomebrew
  fi
}

# copies all fonts into the user font directory (overwriting existing files)
function install_fonts {
  mkdir -p ~/Library/Fonts
  cp -Rf "$SCRIPT_DIR"/fonts/* ~/Library/Fonts/
}

# install other configs
function install_config {

  install_shared_config "$HOME/Library/Application Support/Code/User"

  # link directories
  linkConfig "$SCRIPT_DIR"/config/aerospace ~/.config/aerospace
  linkConfig "$SCRIPT_DIR"/config/sketchybar ~/.config/sketchybar
  linkConfig "$SCRIPT_DIR"/config/hammerspoon ~/.hammerspoon

  # link user files (zsh is the default macOS shell, it sources the same aliases as bash on linux)
  linkConfig "$SCRIPT_DIR"/bash/macos.sh ~/.macos-aliases
  linkConfig "$SCRIPT_DIR"/zsh/.zshrc ~/.zshrc
  linkConfig "$SCRIPT_DIR"/zsh/.zprofile ~/.zprofile
  linkConfig "$SCRIPT_DIR"/config/nano/macos.nanorc ~/.nanorc

  # clipboard history on $mod+shift+v like greenclip (carbon modifiers: control 4096 + shift 512, keycode 9 = v)
  defaults write org.p0deje.Maccy KeyboardShortcuts_popup -string '{"carbonModifiers":4608,"carbonKeyCode":9}'

  # the polybar replacement, now and at login (the config is symlinked, a reload picks up changes)
  if command -v sketchybar >/dev/null; then
    if pgrep -qx sketchybar; then
      sketchybar --reload
    fi
    brew services start sketchybar
  fi
}

# system settings that make macOS behave more like the i3 setup
function install_macos_defaults {
  DEFAULTS_CHANGED=0
  # group windows by app in mission control, otherwise aerospace's hidden windows clutter it
  setDefault com.apple.dock expose-group-apps -bool true
  # "displays have separate spaces" off, recommended by aerospace (requires a logout)
  setDefault com.apple.spaces spans-displays -bool true
  # ctrl+cmd+drag moves a window from anywhere (like i3's floating_modifier)
  setDefault -g NSWindowShouldDragOnGesture -bool true
  # screenshots go to the same place as on linux
  setDefault com.apple.screencapture location -string "$HOME/Pictures/Screenshots"
  setDefault com.apple.dock autohide -bool true
  # sketchybar is drawn over the menu bar, which has to stay visible so windows leave room for it
  setDefault NSGlobalDomain _HIHideMenuBar -bool false
  # no icons (files, drives) on the desktop, like i3
  setDefault com.apple.finder CreateDesktop -bool false
  # no .DS_Store files on network shares and usb drives (local disks can't be turned off)
  setDefault com.apple.desktopservices DSDontWriteNetworkStores -bool true
  setDefault com.apple.desktopservices DSDontWriteUSBStores -bool true

  # free the ctrl shortcuts for aerospace: mission control / app windows (32-35),
  # input source switching (60, 61) and moving between spaces (79-82)
  local id
  for id in 32 33 34 35 60 61 79 80 81 82; do
    disableSymbolicHotkey "$id"
  done
  "$SCRIPT_DIR"/config/aerospace/swap-ctrl-cmd.sh

  # only reload the affected processes when something actually changed
  if [[ "$DEFAULTS_CHANGED" == 1 ]]; then
    /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u 2>/dev/null || true
    killall Dock SystemUIServer Finder 2>/dev/null || true
  else
    echo "macOS settings already applied, nothing to reload"
  fi
}

# run docker through colima (open-source docker desktop alternative)
function install_docker {
  # let the docker cli find the compose and buildx plugins installed by brew
  mkdir -p ~/.docker
  [[ -f ~/.docker/config.json ]] || echo '{}' >~/.docker/config.json
  jq --arg dir "$HOMEBREW_PREFIX/lib/docker/cli-plugins" \
    '.cliPluginsExtraDirs = ((.cliPluginsExtraDirs // []) + [$dir] | unique)' \
    ~/.docker/config.json >~/.docker/config.json.tmp
  mv ~/.docker/config.json.tmp ~/.docker/config.json

  # create the vm once, colima stores these settings in ~/.colima/default/colima.yaml
  if [[ ! -d ~/.colima/default ]]; then
    if [[ "$(uname -m)" == "arm64" ]]; then
      # rosetta lets the vm run amd64 images
      softwareupdate --install-rosetta --agree-to-license
      colima start --vm-type vz --vz-rosetta --mount-type virtiofs
    else
      colima start --vm-type vz --mount-type virtiofs
    fi
    colima stop
  fi

  # start colima now and at login
  brew services start colima
}

# Installs the dependencies through homebrew
function install_dependencies {
  trustTaps "$SCRIPT_DIR"/dependencies/brew.txt
  trustTaps "$SCRIPT_DIR"/dependencies/brew-cask.txt

  # a single failing package shouldn't abort the rest of the install
  set +e
  fileToList "$SCRIPT_DIR"/dependencies/brew.txt | xargs brew install
  fileToList "$SCRIPT_DIR"/dependencies/brew-cask.txt | xargs brew install --cask

  # brew's node doesn't need sudo for global packages
  missingNpmPackages "$SCRIPT_DIR"/dependencies/npm.txt | xargs -r npm install -g
  set -e
}

# =======================================
# User output functions
# =======================================

# Run the intro bit (the banner is in common.sh)
function macos_intro {
  intro
  echo "                         macOS edition                             "
  echo ""
}

# =======================================
# Main loop
# =======================================

clear
macos_intro

ask "Do you want to continue installing my config?" Y || exit 0

# everything below depends on brew
install_homebrew

# Ask for dependency installation
if ask "Do you want to install the applications listed in ./dependencies/brew*.txt? (might prompt for password)" Y; then
  install_dependencies
fi

# Ask for SSH generation
if ask "Do you want to generate a new SSH key?" Y; then
  create_ssh_key
fi
use_ssh_remote

# Ask for config installation
if ask "Do you want to install the config files?" Y; then
  install_config
fi

# Ask for font installation
if ask "Do you want to install the fonts?" Y; then
  install_fonts
fi

# Start docker (colima) at login
if ask "Do you want to set up docker (colima) for this user?" Y; then
  install_docker
fi

# Ask for macOS system settings
if ask "Do you want to apply the macOS system settings for AeroSpace? (requires a logout)" Y; then
  install_macos_defaults
fi

if ask "Do you want to set up a password manager for your keychain?" Y; then
  setup_pass
fi

clear
select_computer macos
clear

echo "Enjoy using my rice! Start AeroSpace and Hammerspoon once and grant them accessibility permissions (Hammerspoon also needs Screen Recording) :)"
