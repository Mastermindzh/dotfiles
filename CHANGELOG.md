# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to date versioning.

## [2026-11-27]

- Added macOS support, installing everything through Homebrew (`dependencies/brew.txt` and `dependencies/brew-cask.txt`)
- `install.sh` picks `install/linux.sh` or `install/macos.sh` based on the OS, the shared helpers and configs are in `install/common.sh`
- Added AeroSpace config with i3 keybindings, control and command are swapped so the super key is the mod
- kitty is the macOS terminal as well, `config/kitty/macos.conf` holds the mac specific settings and the drop-down terminal is kitty's quick access terminal
- Added a zsh config that behaves like the bash config, with macOS alias overrides in `bash/macos.sh`
- Added the `m4-mini` computer (Mac mini M4) with the ollama launch agent from the old mac dotfiles
- Docker on macOS runs through Colima instead of Docker Desktop
- Added `sftpmount` / `sftpumount` on macOS (sshfs on macFUSE)
- Random wallpaper on macOS at login and on `mod+shift+r`
- Smart gaps on macOS (single window without gaps) and no desktop icons
- macOS app launcher opens new windows for running apps, apps grabbing focus no longer switch workspaces
  and windows they open (e.g. Little Zen) follow to the current workspace
- SketchyBar on macOS with the polybar layout, hovering its apple/tray icon reveals the menu bar (`togglebar` switches back to the menu bar)
- SketchyBar hides while an app is fullscreen, e.g. Keynote/PowerPoint presentations (Hammerspoon)
- Global git ignore for `.DS_Store` files, none are written on network/USB drives
- `ctrl(+shift)+arrows` jump/select by word in every macOS app (Hammerspoon)
- Closing the last window of a macOS app quits it (Hammerspoon)
- macOS window switcher (`mod+Tab`), clipboard history (Maccy, `mod+shift+v`), emoji picker (`mod+colon`),
  print screen keys (Shottr replaces flameshot, its cask is disabled) and tidal-hifi keys
- A terminal on workspace 2 at login, DataGrip on workspace 8, Preview and Archive Utility float on macOS
- CPU temperature on SketchyBar (macmon)
- ctrl/cmd are swapped for NoMachine and RustDesk input too (Hammerspoon), the keyboard swap reruns on usb hotplug and wake
- Polybar and SketchyBar status icons are white font awesome/nerd font glyphs instead of emoji,
  the weather icon comes from the shared `scripts/weather.sh`
- Kitty font size is 15 on Linux and 22.5 on macOS
- No "Last login" message in new terminals (`~/.hushlogin`)
- `gimp` and `datagrip` moved to `brew-cask.txt`
- Fixed `clean-all` calling the non-existent `clean-node_modules` (now `clean-node-modules`, also on macOS)
- Computers with a `.macos` marker are only offered on macOS
- Rerunning the installer is safe: trizen is only built when missing, pacman/trizen skip installed packages (`--needed`),
  `brew install` no longer upgrades outdated packages, an existing SSH key and `syncLocalSettings.json` are left alone
- The ASP.NET Core dev certificate is only regenerated when it's missing, expired or broken,
  a valid certificate that isn't trusted everywhere is trusted again instead
- Global npm packages are only installed when missing, macOS settings only restart the Dock/Finder when a value changed,
  SketchyBar is reloaded instead of restarted, the ollama launch agent is only reloaded when it changed or isn't running
  and the SDDM avatar is downloaded once (a failed download no longer leaves a broken avatar)
- When linking a config fails after the existing file was backed up, the original is put back
- Added `shellcheck` to the dependencies with a `.shellcheckrc`
- Fixed `nuget-force-clear-cache` (awk's `$0` was expanded by the shell) and the literal `~` in the dotnet tools `PATH`
- All scripts (except the vendored `bash/Completion` files) pass `shellcheck`, `fixcrlf` now handles file names with spaces
- One-line install on Linux and macOS (`bash -c "$(curl -fsSL .../install.sh)"`): installs git, clones or updates `~/dotfiles` and runs the installer
- The dotfiles remote switches from https to SSH once an SSH key exists

## [2026-09-16]

- Added the `airarch` computer (MacBook Air 2017): alt as i3 mod key, libinput
  trackpad settings, `hid_apple` options and the broadcom wifi driver
- i3 reads `$mod` from the `i3wm.mod` X resource so a computer can override it
- The installer now enables `NetworkManager` instead of only installing it
- Polybar detects the battery/adapter device names instead of hardcoding `BAT1`

## [2024-12-12]

- Switched `notify-osd` for `dunst`
- Switched `pulseaudio` for `pipewire`
  - **note** had to turn master volume on with `alsamixer` and use `sudo alsactl store` to keep the changes
- Included default Xresources file
- updated list with several new packages and removed some old ones

## [2022-08-03]

- Fixed i3lock re-using the last image
- Set up /etc/environment sharing
- Added in greenclip again
- added after install and syncLocalSettings.json

## [2022-07-26]

- Added `vers=2.1` to `mount.cifs` command in [mounts.sh](./bash/mounts.sh) to fix an [upstream bug](https://git.kernel.org/pub/scm/linux/kernel/git/stable/linux.git/commit/?h=linux-5.18.y&id=ca83f50b43a099345e61950f74c4d9eb81c765fe)
- Added a `clean-all` command to clean trash of my hard drives
