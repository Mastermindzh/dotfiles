# dotfiles

This repository holds my Linux config files.

## Mandatory unixporn screenshots

New version as of July 2026:

[![Aura spirit dracula](media/2026-07-20_15-23.png)](media/2026-07-20_15-23.png)

Older versions:

- [dracula](media/2024-dracula.png)
- [dracula2](media/2024-dracula-2.png)
- [dotfiles6](media/dotfiles6.png)
- [dotfiles5-small](media/dotfiles-small-5.png)
- [dotfiles5](media/dotfiles5.png)
- [dotfiles4](https://raw.githubusercontent.com/Mastermindzh/dotfiles/master/media/dotfiles4.jpg)
- [dotfiles3](media/dotfiles3.png)
- [dotfiles2](media/dotfiles2.png)
- [dotfiles](media/dotfiles.png)

## Tools

| Purpose          | Tool                                                                   |
| ---------------- | ---------------------------------------------------------------------- |
| WM               | i3 (i3-gaps)                                                           |
| bar              | polybar                                                                |
| App launcher     | rofi                                                                   |
| Shell            | Bash                                                                   |
| Notifications    | Dunst                                                                  |
| Package managers | Pacman & Trizen                                                        |
| OS               | Arch Linux                                                             |
| Terminal         | kitty                                                                  |
| Editor           | nano & mousepad                                                        |
| Code editor      | vscode                                                                 |
| Browser          | Firefox                                                                |
| File manager     | Thunar                                                                 |
| Music            | Tidal through [Tidal-hifi](https://github.com/Mastermindzh/tidal-hifi) |

## Install

### Fresh Linux or macOS machine:

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/Mastermindzh/dotfiles/master/install.sh)"
```

This installs git when it's missing (Xcode Command Line Tools on macOS, pacman on Linux), clones the repo to `~/dotfiles`
and runs its `install.sh`. Rerunning it pulls the latest changes first. Once the installer has created an SSH key, the
remote is switched to SSH (add `~/.ssh/id_ed25519.pub` to GitHub).

`DOTFILES_BRANCH`, `DOTFILES_DIR` and `DOTFILES_REPO` override the branch, location and repo.

### existing machine

From an existing clone, just run `./install.sh`.

## computer specific setup

When installing symlinks, existing files and directories are moved to timestamped `.backup.*` paths alongside the original.
Correct links are left alone and outdated links are replaced without touching their targets. This also applies to system links.

Nowadays I use a few different computers and I used to apply the base config and configure each pc on its own.
I've grown tired of this approach however so I added a "pc specific" setup in the installer.

The pc specific setup bit will read the folder names in computers, offer you a choice, and execute the install.sh inside that folder.
This allows me to get pc specific settings synced with git and applied easily.

Computers containing a `.macos` marker file are macs; they're only offered on macOS.

## macOS

`./install.sh` picks the installer for the current OS: `install/linux.sh` (pacman/trizen) or `install/macos.sh`, which installs through Homebrew
(`dependencies/brew.txt` for formulae, `dependencies/brew-cask.txt` for apps) and links the shared configs.

| Purpose          | Tool                                                    |
| ---------------- | ------------------------------------------------------- |
| WM               | [AeroSpace](https://github.com/nikitabobko/AeroSpace)   |
| App launcher     | [choose](https://github.com/chipsenkbeil/choose)        |
| Bar              | [SketchyBar](https://github.com/FelixKratz/SketchyBar)  |
| Shell            | zsh, set up to behave like the bash config (`zsh/`)     |
| Package managers | Homebrew                                                |
| Terminal         | kitty (`config/kitty/macos.conf` is only loaded on macs) |
| Docker           | [Colima](https://github.com/abiosoft/colima)            |

- Control and command are swapped (`config/aerospace/swap-ctrl-cmd.sh`, Hammerspoon reruns it when a usb device is plugged in or the mac wakes, `swapctrlcmd` does it by hand),
  so ctrl does the app shortcuts like on linux and the super/win key is the mod.
  kitty sends the control codes for the physical ctrl key, its shortcuts (copy/paste, tabs) stay on `ctrl+shift` like on linux.
  NoMachine and RustDesk bypass that swap (they post key events directly), Hammerspoon swaps ctrl and cmd for their events instead,
  so turn off their own "swap ctrl & command" options.
  Hammerspoon (`config/hammerspoon/init.lua`) makes `ctrl(+shift)+arrows/backspace/delete` work by word in every other app.
- AeroSpace (`config/aerospace/aerospace.toml`) uses the i3 keybindings, `mod+d` opens an app launcher (`choose`, like rofi) that opens a new window for apps that are already running.
- `mod+Tab` switches to any window (`config/aerospace/window-switcher.sh`), `mod+shift+v` is the clipboard history (Maccy) and `mod+shift+;` (`mod+colon`) opens the emoji picker.
- Print screen takes a full screenshot into `~/Pictures/Screenshots`, `mod+Print` opens [Shottr](https://shottr.cc/) to annotate an area
  (like `flameshot gui`) and `mod+shift+Print` does a delayed capture. The flameshot cask is disabled (gatekeeper).
  Hammerspoon handles the key (f13 on pc keyboards, keycode 255 over NoMachine) and needs the Screen Recording permission.
  Shottr asks once to enable its URL scheme (click OK), enable "Run at Startup" in its welcome window.
- `mod+Delete`, `mod+PageDown` and `mod+End` control tidal-hifi (play/pause, next, previous).
- A terminal opens on workspace 2 at login, like i3.
- The drop-down terminal (`mod+shift+enter`) is kitty's `quick-access-terminal` (`config/kitty/quick-access-terminal.conf`).
- A random wallpaper from `wallpapers/images` is set on login, `mod+shift+r` picks a new one like the i3 restart.
- i3's `smart_gaps` is emulated by `config/aerospace/smart-gaps.sh` (a lone window goes gapless fullscreen), desktop icons are hidden.
- Closing the last window of an app quits it like on linux (Hammerspoon), Finder keeps running.
- Apps that grab focus don't switch workspaces (`config/aerospace/no-focus-steal.sh`), like i3.
- SketchyBar (`config/sketchybar`) is drawn over the macOS menu bar with the polybar layout. Hovering the apple (left) or tray (right) icon
  hides it to reveal the menu bar (app menus and tray) until the mouse leaves the top of the screen.
  `togglebar` stops/starts SketchyBar to get the regular menu bar back.
- `.DS_Store` files are ignored globally in git (`config/git/ignore`, linked to `~/.config/git/ignore`), Finder doesn't write them on network/USB drives, `rmdsstore` removes them from the current tree.
- Linux specific aliases are overridden or removed by `bash/macos.sh` (linked to `~/.macos-aliases`).
- `sftpmount user@host[:/path] [name]` mounts a remote dir over sftp in `~/mnt/<name>` (sshfs + macFUSE),
  `sftpumount name` unmounts it, `mod+shift+m` asks for the location in a dialog. macFUSE's kernel extension has to be allowed once (Recovery Mode on Apple Silicon).
- AeroSpace and Hammerspoon need accessibility permissions, Hammerspoon also needs Screen Recording, log out once after the install for the Spaces setting.

## Getting x info to use in i3

Some things are handled by window class/title or have custom resolutions set, the tools below help obtain the info required:

- `xprop` -> displays static `xwindow` info including Window class
- `xwininfo` -> displays `xwindow` info including current size/position

## getting icons

Copy/paste icons from these URLs:

- [https://fontawesome.com/v5/cheatsheet](https://fontawesome.com/v5/cheatsheet)
- [https://fonts.google.com/noto/specimen/Noto+Color+Emoji/glyphs?noto.query=noto+color+emoji](https://fonts.google.com/noto/specimen/Noto+Color+Emoji/glyphs?noto.query=noto+color+emoji)

## after-install

After install read [./docs/afterinstall.md](./docs/afterinstall.md)
