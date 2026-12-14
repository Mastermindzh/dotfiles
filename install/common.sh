#!/bin/bash
# Shared by install/linux.sh and install/macos.sh (sourced, expects SCRIPT_DIR to be the repo root).
# macOS ships bash 3.2, keep this compatible with it.

# =======================================
# Helper functions
# =======================================

# Ask a question and return true or false based on the users input
ask() {
  # from https://djm.me/ask
  local prompt default reply

  while true; do

    if [ "${2:-}" = "Y" ]; then
      prompt="Y/n"
      default=Y
    elif [ "${2:-}" = "N" ]; then
      prompt="y/N"
      default=N
    else
      prompt="y/n"
      default=
    fi
    echo -n "$1 [$prompt] "
    read -r reply </dev/tty

    if [ -z "$reply" ]; then
      reply=$default
    fi

    case "$reply" in
    [Yy]*) return 0 ;;
    [Nn]*) return 1 ;;
    esac

  done
}

# Link a file or directory, optionally using sudo for system destinations.
function linkConfig {
  local src="$1" dest="$2" backup prefix=()
  if [[ ! -e "$src" ]]; then
    echo "Cannot link $dest: missing source $src" >&2
    return 1
  fi
  if [[ -L "$dest" && "$dest" -ef "$src" ]]; then
    return 0
  fi
  [[ ${3:-} == sudo ]] && prefix=(sudo)
  if [[ -L "$dest" ]]; then
    "${prefix[@]}" ln -sfn "$src" "$dest"
    return
  fi
  "${prefix[@]}" mkdir -p "${dest%/*}" || return 1
  if [[ -e "$dest" ]]; then
    backup="$dest.backup.$(date +%Y%m%d%H%M%S)"
    while [[ -e "$backup" || -L "$backup" ]]; do
      backup="$backup.1"
    done
    "${prefix[@]}" mv "$dest" "$backup" || return 1
    echo "Backed up $dest to $backup"
  fi
  "${prefix[@]}" ln -s "$src" "$dest"
}

# print the entries of a dependency file, one per line, without comments (BSD and GNU sed compatible)
function fileToList {
  sed -e 's/#.*$//' "$1" | tr -s '[:space:]' '\n' | grep -v '^$' || true
}

# =======================================
# Installation functions
# =======================================

# configs that are the same on every OS
# USAGE: install_shared_config <vscode user dir>
function install_shared_config {
  local code_dir="$1"

  linkConfig "$SCRIPT_DIR"/wallpapers/images ~/Pictures/wallpapers
  linkConfig "$SCRIPT_DIR"/config/kitty ~/.config/kitty
  linkConfig "$SCRIPT_DIR"/config/poshthemes ~/.config/poshthemes
  linkConfig "$SCRIPT_DIR"/bash/.aliases ~/.aliases

  linkConfig "$SCRIPT_DIR"/bash/.alias.sh ~/.alias
  linkConfig "$SCRIPT_DIR"/config/.gitconfig ~/.gitconfig
  linkConfig "$SCRIPT_DIR"/config/git/ignore ~/.config/git/ignore
  linkConfig "$SCRIPT_DIR"/config/.keychainrc ~/.keychainrc
  linkConfig "$SCRIPT_DIR"/config/opencode/opencode.jsonc ~/.config/opencode/opencode.jsonc

  # create empty .custom alias file
  touch ~/.custom
  touch ~/.variables
  mkdir -p ~/.local/bin
  touch ~/.local/bin/env
  # no "Last login" message in new terminals
  touch ~/.hushlogin

  mkdir -p ~/Pictures/Screenshots

  # files to be copied once
  mkdir -p "$code_dir/globalStorage/zokugun.sync-settings"
  cp "$SCRIPT_DIR"/config/code/syncLocalSettings.json "$code_dir/"
  linkConfig "$SCRIPT_DIR"/config/code/sync-settings.yml "$code_dir/globalStorage/zokugun.sync-settings/settings.yml"
}

# set up a new ssh key
function create_ssh_key {
  ssh-keygen -t ed25519 -C "info@rickvanlieshout.com"
  eval "$(ssh-agent -s)"
}

# set up pass
function setup_pass {
  pass init info@rickvanlieshout.com
}

# offer the computer specific installs (computers/<name>/install.sh), macs are marked with a .macos file
# USAGE: select_computer macos|linux
function select_computer {
  local dir opt computers=()
  for dir in "$SCRIPT_DIR"/computers/*/; do
    if [[ -f "$dir/.macos" ]]; then
      [[ $1 == macos ]] && computers+=("${dir%/}")
    else
      [[ $1 == linux ]] && computers+=("${dir%/}")
    fi
  done
  ((${#computers[@]} > 0)) || return 0

  PS3=$'\n> Please select a specific computer to install or q to finish the install: '
  select opt in "${computers[@]}"; do
    if [[ "$REPLY" == "q" ]]; then
      break
    elif [[ -n "$opt" ]]; then
      bash "$opt/install.sh"
      break
    else
      echo "Invalid option. Try another one."
    fi
  done
}

# =======================================
# User output functions
# =======================================

function intro {
  echo "___  ___          _                      _           _     _     _ "
  echo "|  \/  |         | |                    (_)         | |   | |   ( )"
  echo "| .  . | __ _ ___| |_ ___ _ __ _ __ ___  _ _ __   __| |___| |__ |/ "
  echo "| |\/| |/ _\` / __| __/ _ \ '__| '_ \` _ \| | '_ \ / _' |_  / '_ \  "
  echo "| |  | | (_| \__ \ ||  __/ |  | | | | | | | | | | (_| |/ /| | | |  "
  echo "\_|  |_/\__,_|___/\__\___|_|  |_| |_| |_|_|_| |_|\__,_/___|_| |_|  "
  echo "                                                                   "
}
