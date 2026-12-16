#!/bin/bash
# macOS overrides for the (linux) aliases in .alias.sh
# linked to ~/.macos-aliases and sourced at the end of ~/.alias, works in bash and zsh

# remove linux-only aliases that have no macOS equivalent
unalias aur update-av updatekeys updatemirrors clean-pacmancache clean-trizen-cache clean-journal \
  clean-pacman-unused temp preferredapps wifimenu enable-wifi scan-wifi mountshares mountcalibre xpid \
  unlockuser addwireguard defaultfonts update-grub chrome teams handbrake cura cal internalip 2>/dev/null

## homebrew
alias update='brew update && brew upgrade'
alias remove-orphans='brew autoremove'
alias installed='brew leaves'
alias aurinstalled='brew list --cask'
alias clean-brew='brew cleanup --prune=all'
alias clean-trash='rm -rf ~/.Trash/*'
alias clean-all='clean-brew && docker-clean-all && clean-node-modules && clean-trash'

## systeminfo
alias meminfo='top -l 1 -s 0 | grep PhysMem'
alias cpuinfo='sysctl -n machdep.cpu.brand_string && sysctl hw.ncpu hw.physicalcpu hw.memsize'
alias psmem='ps aux | sort -nr -k 5 | head -n 5'

# ip of the interface used for the default route
function internalip {
  ipconfig getifaddr "$(route -n get default | awk '/interface:/ {print $2}')"
}

# utility
alias list='ls -1A'
alias nomachine='open -a NoMachine'
alias swapctrlcmd='~/.config/aerospace/swap-ctrl-cmd.sh'
alias rmdsstore='find . -name .DS_Store -delete'

# sketchybar draws over the macOS menu bar, stopping it brings the regular bar back
function togglebar {
  if pgrep -xq sketchybar; then
    brew services stop sketchybar
  else
    brew services start sketchybar
  fi
}
alias suspend='pmset sleepnow'
alias syncthinggui='open http://localhost:8384/'
alias crypto='curl -s "rate.sx?qF" | ghead -n -2 | tail -n +10'
alias "set-timezone-romania"='sudo systemsetup -settimezone Europe/Bucharest'
alias "set-timezone-netherlands"='sudo systemsetup -settimezone Europe/Amsterdam'

# function to kill a port
function killport {
  if [ -z "$1" ]; then
    echo "please specify a port to kill"
  else
    lsof -ti "tcp:$1" | xargs kill -9
  fi
}

function notify-test {
  osascript -e 'display notification "urgency=normal" with title "Test" subtitle "notify-test"'
}

# mount a remote dir over sftp in ~/mnt/<name>, works with hosts from ~/.ssh/config
# USAGE: sftpmount user@host[:/remote/path] [name]
function sftpmount {
  if [ -z "$1" ]; then
    echo "Usage: sftpmount user@host[:/remote/path] [name]"
    return 1
  fi
  local remote="$1"
  local name="${2:-${1#*@}}"
  name="${name%%:*}"
  [[ "$remote" == *:* ]] || remote="$remote:"

  mkdir -p "$HOME/mnt/$name"
  sshfs "$remote" "$HOME/mnt/$name" \
    -o volname="$name",reconnect,ServerAliveInterval=15,ServerAliveCountMax=3,follow_symlinks,defer_permissions,noappledouble &&
    open "$HOME/mnt/$name"
}

# USAGE: sftpumount name
function sftpumount {
  if [ -z "$1" ]; then
    # shellcheck disable=SC2012 # the mount names are plain directory names made by sftpmount
    echo "Usage: sftpumount name (mounted: $(ls ~/mnt 2>/dev/null | tr '\n' ' '))"
    return 1
  fi
  diskutil unmount "$HOME/mnt/$1" && rmdir "$HOME/mnt/$1"
}
