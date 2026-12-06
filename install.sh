#!/usr/bin/env bash
# Bootstrap a Mac with my coding setup.
#
#   ./install.sh            full setup: Homebrew, packages, symlinks, tool setup
#   ./install.sh link       only (re)create the config symlinks
#   ./install.sh brew       only install packages from the Brewfile
#   ./install.sh dump       update the Brewfile from what is installed right now
#
# Safe to re-run. Existing files are moved to ~/.dotfiles-backup/<timestamp>/
# before being replaced by a symlink.

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# repo path -> location on disk
LINKS=(
  "zsh/.zshrc                          :$HOME/.zshrc"
  "zsh/.zprofile                       :$HOME/.zprofile"
  "zsh/.zshenv                         :$HOME/.zshenv"
  "git/.gitconfig                      :$HOME/.gitconfig"
  "git/hooks                           :$HOME/.config/git/hooks"
  "starship/starship.toml              :$HOME/.config/starship.toml"
  "ghostty/config                      :$HOME/.config/ghostty/config"
  "zed/settings.json                   :$HOME/.config/zed/settings.json"
  "nvim                                :$HOME/.config/nvim"
  "opencode/opencode.jsonc             :$HOME/.config/opencode/opencode.jsonc"
  "gh/config.yml                       :$HOME/.config/gh/config.yml"
  "claude/keybindings.json             :$HOME/.claude/keybindings.json"
  "claude/themes/catppuccin-mocha.json :$HOME/.claude/themes/catppuccin-mocha.json"
  "claude/skills/school-presentation   :$HOME/.claude/skills/school-presentation"
  "pi/settings.json                    :$HOME/.pi/agent/settings.json"
  "pi/extensions/minimal-mode.ts       :$HOME/.pi/agent/extensions/minimal-mode.ts"
  "pi/themes/catppuccin-mocha.json     :$HOME/.pi/agent/themes/catppuccin-mocha.json"
)

bold() { printf '\n\033[1;35m==> %s\033[0m\n' "$*"; }
info() { printf '    %s\n' "$*"; }

install_xcode_tools() {
  if ! xcode-select -p >/dev/null 2>&1; then
    bold "Installing Xcode Command Line Tools"
    xcode-select --install
    info "Finish the installer window, then re-run ./install.sh"
    exit 0
  fi
}

install_homebrew() {
  if ! command -v brew >/dev/null 2>&1 && [[ ! -x /opt/homebrew/bin/brew ]]; then
    bold "Installing Homebrew"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
  eval "$(/opt/homebrew/bin/brew shellenv)"
}

# Rust comes first: the Brewfile also installs cargo tools.
install_rust() {
  if [[ ! -x "$HOME/.cargo/bin/rustup" ]]; then
    bold "Installing Rust (rustup)"
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
  fi
  export PATH="$HOME/.cargo/bin:$PATH"
}

brew_bundle() {
  bold "Installing packages from Brewfile"
  brew bundle --file="$DOTFILES/Brewfile"
}

link_one() {
  local src="$DOTFILES/$1" dest="$2"
  if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
    info "ok      ${dest/#$HOME/~}"
    return
  fi
  mkdir -p "$(dirname "$dest")"
  if [[ -e "$dest" || -L "$dest" ]]; then
    local backup="$BACKUP_DIR/${dest#$HOME/}"
    mkdir -p "$(dirname "$backup")"
    mv "$dest" "$backup"
    info "backup  ${dest/#$HOME/~} -> ${backup/#$HOME/~}"
  fi
  ln -s "$src" "$dest"
  info "linked  ${dest/#$HOME/~}"
}

link_all() {
  bold "Linking configs"
  local entry src dest
  for entry in "${LINKS[@]}"; do
    src="$(echo "${entry%%:*}" | xargs)"
    dest="$(echo "${entry#*:}" | xargs)"
    link_one "$src" "$dest"
  done
}

# Claude Code's settings.json is not symlinked: Orca and Claude Code write
# machine-specific hooks into it. Instead, merge the repo's keys on top.
merge_claude_settings() {
  bold "Merging Claude Code settings"
  mkdir -p "$HOME/.claude"
  python3 - "$DOTFILES/claude/settings.json" "$HOME/.claude/settings.json" <<'PY'
import json, os, sys
src, dest = sys.argv[1], sys.argv[2]
current = json.load(open(dest)) if os.path.exists(dest) else {}
current.update(json.load(open(src)))
json.dump(current, open(dest, "w"), indent=2)
PY
  info "ok      ~/.claude/settings.json"
}

setup_tools() {
  bold "Setting up language tools"
  if command -v fnm >/dev/null 2>&1 && [[ -z "$(fnm list 2>/dev/null | grep -v system)" ]]; then
    info "installing Node LTS (fnm)"
    fnm install --lts
  fi
  if command -v nvim >/dev/null 2>&1; then
    info "installing Neovim plugins (pinned by lazy-lock.json)"
    nvim --headless "+Lazy! restore" +qa >/dev/null 2>&1 || true
  fi
  info "zsh plugins (zinit, starship, ...) install themselves on first shell start"
}

next_steps() {
  bold "Done"
  info "Open a new Ghostty window to load the shell."
  command -v gh >/dev/null && ! gh auth status >/dev/null 2>&1 && info "Log in to GitHub:  gh auth login"
  info "Log in to Claude Code:  claude   |   pi:  pi (then /login)"
  [[ -d "$BACKUP_DIR" ]] && info "Your old files are in ${BACKUP_DIR/#$HOME/~}"
  return 0
}

case "${1:-all}" in
  all)
    install_xcode_tools
    install_homebrew
    install_rust
    brew_bundle
    link_all
    merge_claude_settings
    setup_tools
    next_steps
    ;;
  link)  link_all; merge_claude_settings; next_steps ;;
  brew)  install_homebrew; install_rust; brew_bundle ;;
  dump)  brew bundle dump --file="$DOTFILES/Brewfile" --force && bold "Brewfile updated" ;;
  *)     sed -n '2,10p' "$0"; exit 1 ;;
esac
