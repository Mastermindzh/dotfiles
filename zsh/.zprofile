#!/bin/zsh
# macOS login shell setup (the linux counterpart is config/.bash_profile)

# load homebrew (apple silicon or intel)
for brew_bin in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  if [[ -x "$brew_bin" ]]; then
    eval "$("$brew_bin" shellenv zsh)"
    break
  fi
done
unset brew_bin

export PATH="$HOME/.local/bin:$HOME/bin:$PATH"
