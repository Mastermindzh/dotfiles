#!/bin/zsh
# zsh config that behaves (mostly) like bash/.bashrc, used on macOS

# sourceIfExists
function sourceIfExists() {
  [[ -f "$1" ]] && source "$1"
}

# If not running interactively, don't do anything
[[ -o interactive ]] || return

# =======================================
# Make zsh behave like bash
# =======================================

bindkey -e                       # emacs keybindings, even when $EDITOR is vi
setopt interactive_comments      # allow # comments on the command line
setopt no_nomatch                # pass unmatched globs through as-is
setopt no_beep
setopt append_history hist_ignore_dups hist_ignore_space
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000

# word movement/deletion stops at the same characters as in bash
autoload -U select-word-style
select-word-style bash

bindkey '^U' backward-kill-line  # ctrl+u deletes to the start of the line
bindkey '^[[H' beginning-of-line # home
bindkey '^[[F' end-of-line       # end
bindkey '^[[3~' delete-char      # delete

# completion: complete the common prefix, list the options on the second tab
fpath=("${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh/site-functions" $fpath)
autoload -Uz compinit && compinit
unsetopt auto_menu
setopt bash_auto_list

# =======================================
# Same setup as bash/.bashrc
# =======================================

source ~/.alias
sourceIfExists ~/.custom
sourceIfExists ~/.variables
sourceIfExists ~/.env

# zsh equivalents of the bash-only history aliases
alias disableHistory='fc -p'
alias enableHistory='fc -P'

# tools like ctop and dive ignore docker contexts, point them at colima's socket
[[ -d ~/.colima ]] && export DOCKER_HOST="unix://$HOME/.colima/default/docker.sock"

export NVM_DIR="$HOME/.nvm"
if [[ -f "${HOMEBREW_PREFIX:-/opt/homebrew}/opt/nvm/nvm.sh" ]]; then
  # Load nvm once, on the first interactive Node command.
  function nvm node npm npx corepack yarn pnpm {
    local requested=$0
    unfunction nvm node npm npx corepack yarn pnpm
    source "${HOMEBREW_PREFIX:-/opt/homebrew}/opt/nvm/nvm.sh" || return 1
    "$requested" "$@"
  }
fi

command -v thefuck >/dev/null && eval "$(thefuck --alias)"
command -v oh-my-posh >/dev/null && eval "$(oh-my-posh init zsh --config ~/.config/poshthemes/mastermindzh.yaml)"

# load keychain with private key
if command -v keychain >/dev/null; then
  if [[ -f "$HOME/.ssh/id_ed25519" ]]; then
    eval "$(keychain --eval --quiet ~/.ssh/id_ed25519)"
  elif [[ -f "$HOME/.ssh/id_rsa" ]]; then
    # fallback to older rsa
    eval "$(keychain --eval --quiet ~/.ssh/id_rsa)"
  fi
fi

command -v pyenv >/dev/null && eval "$(pyenv init - zsh)"

export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

sourceIfExists "$HOME/.local/bin/env"
