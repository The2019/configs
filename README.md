# configs

My macOS coding setup: shell, editors, terminal and AI coding agents, all
Catppuccin Mocha.

| Tool | What's here | Lives at |
| --- | --- | --- |
| **zsh** | zinit plugins, fzf-tab, zoxide, history settings | `~/.zshrc`, `~/.zprofile`, `~/.zshenv` |
| **Starship** | prompt | `~/.config/starship.toml` |
| **Ghostty** | terminal | `~/.config/ghostty/config` |
| **Zed** | editor settings, theme overrides, Ollama edit predictions | `~/.config/zed/settings.json` |
| **LazyVim** | Neovim config + pinned plugin versions | `~/.config/nvim/` |
| **Claude Code** | theme, keybindings, skills | `~/.claude/` |
| **pi** | settings, extensions, theme | `~/.pi/agent/` |
| **opencode** | MCP servers | `~/.config/opencode/opencode.jsonc` |
| **git / gh** | user, LFS, gh aliases, global hook that strips AI co-author lines | `~/.gitconfig`, `~/.config/gh/config.yml` |
| **Homebrew** | every formula, cask and cargo tool | `Brewfile` |

## New Mac

```sh
xcode-select --install          # git + compilers; wait for it to finish
git clone https://github.com/The2019/configs.git ~/Documents/03-coding/configs
cd ~/Documents/03-coding/configs
./install.sh
```

`install.sh` installs Homebrew, Rust, everything in the `Brewfile`, symlinks the
configs into place, installs Node LTS and the Neovim plugins. Then log in:
`gh auth login`, `claude`, `pi`.

Re-running it is safe. Anything it would overwrite is moved to
`~/.dotfiles-backup/<timestamp>/` first.

## Day to day

The configs are **symlinked**, so editing `~/.zshrc` or Zed's settings edits
the file in this repo. To save changes:

```sh
cd ~/Documents/03-coding/configs
./install.sh dump               # only if you installed/removed brew packages
git add -A && git commit -m "update configs" && git push
```

On another machine: `git pull`, and `./install.sh link` if new files were added.

| Command | Does |
| --- | --- |
| `./install.sh` | full setup |
| `./install.sh link` | only (re)create the symlinks |
| `./install.sh brew` | only install the Brewfile |
| `./install.sh dump` | rewrite the Brewfile from what's installed now |

## No AI co-authors

`git/hooks/commit-msg` is installed globally (`core.hooksPath`). It removes
`Co-authored-by:` / "Generated with" lines from Claude, Cursor, Copilot,
opencode, Codex, Gemini, etc. from every commit on this machine; human
co-authors are kept. A repo's own `.git/hooks` still run. Claude Code's own
attribution is also turned off in `claude/settings.json`.

## Not in this repo (on purpose)

- **Logins and keys**: `~/.pi/agent/auth.json`, `~/.config/gh/hosts.yml`,
  `~/.ssh`, `~/.claude.json`. Log in again after a reset.
- **Claude Code `settings.json`** is merged, not symlinked: Orca writes
  machine-specific hooks into it. Only the keys in `claude/settings.json`
  are managed here.
- **History, sessions, caches.**

## Adding a new config

1. Copy the file into a folder here, e.g. `cp ~/.config/foo/config foo/config`.
2. Add a line to `LINKS` in `install.sh`: `"foo/config :$HOME/.config/foo/config"`.
3. Run `./install.sh link`, then commit.
