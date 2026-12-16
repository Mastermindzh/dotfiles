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
  if ! "${prefix[@]}" ln -s "$src" "$dest"; then
    # don't leave the destination empty, put the original back
    if [[ -n "$backup" ]] && "${prefix[@]}" mv "$backup" "$dest"; then
      echo "Linking $dest failed, restored the original" >&2
    fi
    return 1
  fi
}

# print the entries of a dependency file, one per line, without comments (BSD and GNU sed compatible)
function fileToList {
  sed -e 's/#.*$//' "$1" | tr -s '[:space:]' '\n' | grep -v '^$' || true
}

# prints the packages from an npm list file that aren't installed globally yet (version specs like pkg@1 are honoured)
function missingNpmPackages {
  local pkg
  for pkg in $(fileToList "$1"); do
    npm ls -g --depth=0 "$pkg" >/dev/null 2>&1 || echo "$pkg"
  done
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

  # files to be copied once, later changes made by VS Code are kept
  mkdir -p "$code_dir/globalStorage/zokugun.sync-settings"
  if [[ ! -e "$code_dir/syncLocalSettings.json" ]]; then
    cp "$SCRIPT_DIR"/config/code/syncLocalSettings.json "$code_dir/"
  fi
  linkConfig "$SCRIPT_DIR"/config/code/sync-settings.yml "$code_dir/globalStorage/zokugun.sync-settings/settings.yml"
}

# set up a new ssh key, an existing key is never overwritten
function create_ssh_key {
  if [[ -e ~/.ssh/id_ed25519 ]]; then
    echo "Skipping SSH key generation: ~/.ssh/id_ed25519 already exists"
    return 0
  fi
  ssh-keygen -t ed25519 -C "info@rickvanlieshout.com"
  eval "$(ssh-agent -s)"
}

# a one-line install clones over https (there's no ssh key yet), switch to ssh once there's a key so pushing works
function use_ssh_remote {
  local url
  [[ -f ~/.ssh/id_ed25519 ]] || return 0
  url="$(git -C "$SCRIPT_DIR" remote get-url origin 2>/dev/null)" || return 0
  if [[ "$url" == https://github.com/* ]]; then
    url="${url#https://github.com/}"
    url="git@github.com:${url%.git}.git"
    git -C "$SCRIPT_DIR" remote set-url origin "$url"
    echo "Switched the dotfiles remote to $url, add ~/.ssh/id_ed25519.pub to GitHub to pull and push"
  fi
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
