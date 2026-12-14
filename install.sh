#!/bin/bash
# Installs the dotfiles, picks the installer for the current OS (install/linux.sh or install/macos.sh).
# Shared helpers and configs live in install/common.sh.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

case "$(uname -s)" in
Linux) exec bash "$SCRIPT_DIR"/install/linux.sh ;;
Darwin) exec bash "$SCRIPT_DIR"/install/macos.sh ;;
*)
  echo "Unsupported OS: $(uname -s)"
  exit 1
  ;;
esac
