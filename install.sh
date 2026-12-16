#!/bin/bash
# Installs the dotfiles, picks the installer for the current OS (install/linux.sh or install/macos.sh).
# Shared helpers and configs live in install/common.sh.
#
# One-line install, clones the repo to ~/dotfiles first (or updates an existing clone):
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/Mastermindzh/dotfiles/master/install.sh)"
# DOTFILES_BRANCH and DOTFILES_DIR override the branch and location.

set -e

DOTFILES_REPO="${DOTFILES_REPO:-https://github.com/Mastermindzh/dotfiles.git}"
DOTFILES_BRANCH="${DOTFILES_BRANCH:-master}"
DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"

# a fresh mac only has a git stub that asks to install the command line tools
function ensure_git {
  case "$(uname -s)" in
  Darwin)
    if ! xcode-select -p >/dev/null 2>&1; then
      xcode-select --install || true
      echo "Waiting for the Command Line Tools installation to finish..."
      until xcode-select -p >/dev/null 2>&1; do sleep 5; done
    fi
    ;;
  Linux)
    command -v git >/dev/null || sudo pacman -S --needed --noconfirm git
    ;;
  esac
}

# clone the repo (or update an existing clone) and run its installer
function bootstrap {
  ensure_git
  if [[ -d "$DOTFILES_DIR/.git" && -f "$DOTFILES_DIR/install/common.sh" ]]; then
    git -C "$DOTFILES_DIR" pull --ff-only || echo "Couldn't update $DOTFILES_DIR, installing the current version" >&2
  elif [[ -e "$DOTFILES_DIR" ]]; then
    echo "$DOTFILES_DIR already exists and isn't a clone of the dotfiles, move it out of the way first" >&2
    exit 1
  else
    git clone --branch "$DOTFILES_BRANCH" "$DOTFILES_REPO" "$DOTFILES_DIR"
  fi
  exec bash "$DOTFILES_DIR/install.sh"
}

# started through curl (no script file) or copied somewhere on its own
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-}")" && pwd)"
if [[ -z "${BASH_SOURCE[0]:-}" || ! -f "$SCRIPT_DIR/install/common.sh" ]]; then
  bootstrap
fi

case "$(uname -s)" in
Linux) exec bash "$SCRIPT_DIR"/install/linux.sh ;;
Darwin) exec bash "$SCRIPT_DIR"/install/macos.sh ;;
*)
  echo "Unsupported OS: $(uname -s)"
  exit 1
  ;;
esac
