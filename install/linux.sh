#!/bin/bash
# Arch Linux installer, run through ../install.sh

# =======================================
# Script setup
# =======================================

set -e
set -o pipefail

# Absolute path to the repo root, so symlink targets are correct regardless of the caller's working directory.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$SCRIPT_DIR"/install/common.sh

# create and copy files to directory
function copyToDir {
  echo "$2" | sed 's%/[^/]*$%/%' | xargs mkdir -p
  cp "$1" "$2"
}

# =======================================
# Installation functions
# =======================================

# moves all fonts into the fonts directories (overwriting existing files)
function install_fonts {
  mkdir -p ~/.fonts
  mkdir -p ~/.local/share/fonts
  sudo mkdir -p /usr/local/share/fonts
  cp -Rf "$SCRIPT_DIR"/fonts/* ~/.fonts
  cp -Rf "$SCRIPT_DIR"/fonts/* ~/.local/share/fonts
  sudo cp -Rf "$SCRIPT_DIR"/fonts/* /usr/local/share/fonts

  # standardize the generic font families (monospace/sans-serif/serif) on Ubuntu.
  mkdir -p ~/.config/fontconfig
  linkConfig "$SCRIPT_DIR"/config/fontconfig/fonts.conf ~/.config/fontconfig/fonts.conf
  # system scope is needed for the SDDM greeter, which runs as the sddm user
  linkConfig "$SCRIPT_DIR"/config/fontconfig/fonts.conf /etc/fonts/local.conf sudo

  # refresh the fontconfig cache so changes take effect immediately
  fc-cache -f >/dev/null 2>&1
}

# install trizen, an aur helper (skipped when it's already installed)
function install_trizen {
  if command -v trizen >/dev/null; then
    return 0
  fi
  local build_dir
  build_dir=$(mktemp -d)
  git clone https://aur.archlinux.org/trizen.git "$build_dir"
  (cd "$build_dir" && makepkg -si)
  rm -rf "$build_dir"
}
# Sets up time and date related stuff
function setDateTimeConfig {
  systemctl enable ntpd
  timedatectl set-ntp true
  linkConfig "$SCRIPT_DIR"/config/networkmanager/09-timezone /etc/NetworkManager/dispatcher.d/09-timezone sudo
}

function install_gtk {
  mkdir -p "$HOME/.config/gtk-3.0"
  mkdir -p "$HOME/.config/gtk-4.0"
  linkConfig "$SCRIPT_DIR"/config/gtk/settings.ini ~/.gtkrc-2.0.mine
  linkConfig "$SCRIPT_DIR"/config/gtk/settings.ini ~/.config/gtk-3.0/settings.ini
  linkConfig "$SCRIPT_DIR"/config/gtk/settings.ini ~/.config/gtk-4.0/settings.ini

  gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
  gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'
}

function install_docker {
  sudo systemctl enable docker
  sudo usermod -aG docker "$USER"

}

# install .NET / C# development tooling and aliases (opt-in, not used on all machines)
function install_dotnet {
  set +e
  fileToList "$SCRIPT_DIR"/dependencies/dotnet.txt | xargs trizen -S --needed --noconfirm
  set -e

  # link the dotnet aliases / environment so ~/.alias sources them
  linkConfig "$SCRIPT_DIR"/bash/dotnet.sh ~/.dotnet-aliases

  # generate and trust the ASP.NET Core HTTPS development certificate, but only when needed.
  # Sourcing dotnet.sh first sets SSL_CERT_DIR, which the trust check relies on.
  source "$SCRIPT_DIR"/bash/dotnet.sh
  local cert_status=0
  dotnet dev-certs https --check --trust >/dev/null 2>&1 || cert_status=$?
  case $cert_status in
  0) echo "Skipping ASP.NET Core dev certificate: already valid and trusted" ;;
  # valid, but not trusted everywhere (e.g. a new browser profile): trust the existing certificate
  7) dotnet dev-certs https --trust ;;
  # missing, expired or broken: clean up and generate a new one
  *) dotnet-trust-dev-cert ;;
  esac
}

# install other configs
function install_config {

  install_gtk
  install_shared_config ~/.config/Code/User

  # link directories
  linkConfig "$SCRIPT_DIR"/i3 ~/.config/i3
  linkConfig "$SCRIPT_DIR"/config/terminal/xfce4-term ~/.config/xfce4/terminal
  linkConfig "$SCRIPT_DIR"/config/polybar ~/.config/polybar
  linkConfig "$SCRIPT_DIR"/config/xfce4 ~/.config/xfce4/xfconf/xfce-perchannel-xml
  linkConfig "$SCRIPT_DIR"/config/rofi ~/.config/rofi

  # link user files
  linkConfig "$SCRIPT_DIR"/bash/.bashrc ~/.bashrc
  linkConfig "$SCRIPT_DIR"/config/nano/.nanorc ~/.nanorc
  linkConfig "$SCRIPT_DIR"/config/.Xresources ~/.Xresources
  linkConfig "$SCRIPT_DIR"/bash/.powerline-shell.json ~/.powerline-shell.json
  mkdir -p ~/.config/dunst
  linkConfig "$SCRIPT_DIR"/config/dunstrc ~/.config/dunst/dunstrc

  linkConfig "$SCRIPT_DIR"/config/mimeapps.list ~/.config/mimeapps.list
  linkConfig "$SCRIPT_DIR"/config/greenclip.toml ~/.config/greenclip.toml
  linkConfig "$SCRIPT_DIR"/config/terminalrc ~/.config/xfce4/terminal/terminalrc

  if [[ -f "$SCRIPT_DIR"/config/.npmrc ]]; then
    linkConfig "$SCRIPT_DIR"/config/.npmrc ~/.npmrc
  else
    echo "Skipping optional config/.npmrc: not present" >&2
  fi
  linkConfig "$SCRIPT_DIR"/config/user-dirs.dirs ~/.config/user-dirs.dirs
  mkdir -p ~/.pulse
  linkConfig "$SCRIPT_DIR"/config/pulse/daemon.conf ~/.pulse/daemon.conf
  linkConfig "$SCRIPT_DIR"/config/picom.conf ~/.config/picom.conf

  # link autorandr files
  mkdir -p "$HOME/.config/autorandr"
  linkConfig "$SCRIPT_DIR"/config/autorandr/postswitch ~/.config/autorandr/postswitch

  # link system files / directories
  linkConfig "$SCRIPT_DIR"/config/package-managers/pacman.conf /etc/pacman.conf sudo
  linkConfig "$SCRIPT_DIR"/config/package-managers/makepkg.conf /etc/makepkg.conf sudo
  linkConfig "$SCRIPT_DIR"/config/ntp.conf /etc/ntp.conf sudo
  linkConfig "$SCRIPT_DIR"/bash/Completion /etc/bash_completion.d/Completion sudo
  linkConfig "$SCRIPT_DIR"/config/environment /etc/environment sudo
  linkConfig "$SCRIPT_DIR"/config/.bash_profile ~/.bash_profile

  # system fixes
  echo fs.inotify.max_user_watches=524288 | sudo tee /etc/sysctl.d/40-max-user-watches.conf && sudo sysctl --system

  # flameshot config
  mkdir -p ~/.config/flameshot
  linkConfig "$SCRIPT_DIR"/config/flameshot.ini ~/.config/flameshot/flameshot.ini

  setDateTimeConfig
  setup_groups mastermindzh
}

# Installs the dependencies on Arch Linux
function install_dependencies {
  fileToList "$SCRIPT_DIR"/dependencies/pacman.txt | xargs sudo pacman --noconfirm --needed -S

  install_trizen
  set +e
  fileToList "$SCRIPT_DIR"/dependencies/aur.txt | xargs trizen -S --needed --noconfirm
  set -e

  missingNpmPackages "$SCRIPT_DIR"/dependencies/npm.txt | xargs -r sudo npm install -g

  # enable services
  sudo systemctl enable tlp
  sudo systemctl enable --now NetworkManager.service

  # pipewire replaces pulseaudio, but its units live in the user session
  systemctl --user enable --now pipewire pipewire-pulse wireplumber || true
}

# set up groups for specific user
function setup_groups {
  local user=${1:-mastermindzh}
  sudo usermod -a -G video "$user"
}


# =======================================
# User output functions
# =======================================

# Run the intro bit (the banner is in common.sh)
function linux_intro {
  intro
  echo "                                                                   "
  echo "                  __ _                       _                     "
  echo "                 / _(_)         ___         (_)                    "
  echo "  ___ ___  _ __ | |_ _  __ _   ( _ )    _ __ _  ___ ___            "
  echo " / __/ _ \| '_ \|  _| |/ _\` |  / _ \/\ | '__| |/ __/ _ \          "
  echo "| (_| (_) | | | | | | | (_| | | (_>  < | |  | | (_|  __/           "
  echo " \___\___/|_| |_|_| |_|\__, |  \___/\/ |_|  |_|\___\___|           "
  echo "                        __/ |                                      "
  echo "                       |___/                     "
  echo ""
}

# shellcheck disable=SC2028 # ascii art, the backslashes are printed as-is
function computer {
  echo "         /\	"
  echo "        /  \         	"
  echo "       /_ %%==O=%      _____________	"
  echo "          %  - -%     |        '\\\\\\\\\\"
  echo "     _____c%   > __   |        ' ____|_	"
  echo "    (_|. .  % \` % .'  |   +    '||::::::	"
  echo "     ||. ___)%%%%_.'  |        '||_____|	"
  echo "     ||.(  \ ~ / ,)'  \'_______|_____|	"
  echo "     || /|  \'/  |\   ___/____|___\___	"
  echo "    _,,,;!___*_____\_|    _    '  <<<:|	"
  echo "   /     /|          |_________'___o_o| 	"
  echo "  /_____/ /	"
  echo "  |:____|/  \"Boy, I LOVE this stuff\".	"
  echo ""
  echo ""
}

# =======================================
# Main loop
# =======================================

clear
linux_intro

ask "Do you want to continue installing my config and rice?" Y || exit 0

# Ask for dependency installation
if ask "Do you want to install the applications listed in ./dependencies? (might prompt for password)" Y; then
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

# Autostart docker and add user
if ask "Do you want to set up docker for this user?" Y; then
  install_docker
fi

# ask to set up .NET / C# development (not used on all machines)
if ask "Do you want to set up .NET / C# development tooling?" N; then
  install_dotnet
fi

# Autostart docker and add user
if ask "Do you want to set up a password manager for your keychain?" Y; then
  setup_pass
fi

# ask to enable the display manager
if ask "Do you want to enable sddm?" Y; then
  sudo systemctl set-default graphical.target
  sudo systemctl enable sddm.service
  sudo mkdir -p "/etc/sddm.conf.d/"
  # download the avatar once, a failed download doesn't leave a broken file behind
  face=/usr/share/sddm/faces/mastermindzh.face.icon
  if [[ ! -s "$face" ]]; then
    face_tmp="$(mktemp)"
    if curl -fsSL "https://gravatar.com/avatar/$(echo -n "info@rickvanlieshout.com" | md5sum - | cut -d' ' -f1)?s=1024" -o "$face_tmp"; then
      sudo install -Dm644 "$face_tmp" "$face"
    else
      echo "Could not download the SDDM avatar, skipping" >&2
    fi
    rm -f "$face_tmp"
  fi
  linkConfig "$SCRIPT_DIR"/config/sddm/default.conf /etc/sddm.conf.d/default.conf sudo
fi

clear
computer
select_computer linux
clear

echo "Enjoy using my rice! Do not forget to select i3 in sddm :)"
