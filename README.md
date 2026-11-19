# Dotfiles

My personal terminal configuration dotfiles. The repo mirrors `$HOME`: every
tracked file sits at the path it should occupy in your home directory, and
[GNU Stow](https://www.gnu.org/software/stow/) symlinks it into place.

## What's Included

- [Vim](https://github.com/vim/vim) configuration with [pathogen](https://github.com/tpope/vim-pathogen), [onedark](https://github.com/joshdick/onedark.vim), and [lightline](https://github.com/itchyny/lightline.vim)
- [Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh) configured with the plugins: `git`, [fzf](https://github.com/junegunn/fzf), [zoxide](https://github.com/ajeetdsouza/zoxide), [you-should-use](https://github.com/MichaelAquilina/zsh-you-should-use), [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting), and [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions)
- [Ripgrep](https://github.com/BurntSushi/ripgrep), [GitHub CLI (gh)](https://cli.github.com/)
- [Herdr](https://herdr.dev) with basic QOL configs
- [Codex](https://developers.openai.com/codex) configured with AGENTS.md, MCP servers, and skills
- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) sharing configuration from Codex, MCPs, hooks and a custom statusline
- [llama.cpp](https://github.com/ggml-org/llama.cpp) build pipeline and serving utilities
- Rust toolchain (`rustup`/`cargo`) on `PATH`, plus the `rust-analyzer-lsp` Claude Code plugin for language support

## Requirements

- Linux (developed/deployed on Ubuntu WSL)
- [Homebrew](https://brew.sh) installed (Linuxbrew)
- `curl` and `git` on `PATH`

Everything else is installed by `setup.sh`. **No root required**

## Quick Start

```bash
cd "$HOME"
git clone git@github.com:ekatiyar/dotfiles.git
./dotfiles/setup.sh
gh auth login
exec zsh
```

Rerun `setup.sh` after pulling changes. It installs missing tools, updates
submodules, and links the dotfiles into `$HOME` with GNU Stow. If Stow adopts
an existing file into the checkout, review it with `git diff`.

## Shell layout

`.zshrc` loads `.bashrc`, which sources `.bash_aliases` and `.bash_functions`.
Put shared shell settings in `.bashrc` and zsh-specific settings in `.zshrc`.

- `.llama_functions` defines `llmb` and `llama-router`.

## Agent Skills

- Third-party skills come from upstream repos checked out as submodules under
  `vendor/` and are symlinked into `.agents/skills/`.

- `.agents/skills/` is the single source of truth for Claude Code too. The repo
  commits a relative symlink `.claude/skills → ../.agents/skills`.

## MCP servers

Claude Code and Codex configure Firefox and GitHub. Claude Code also configures
Reddit. See [.claude/.mcp.json](.claude/.mcp.json) and
[.codex/config.toml](.codex/config.toml).

## Local LLM & Claude Integration

- `llmb` — pulls latest and builds `llama-cli`/`llama-server`
- `llama-router` — serves model presets from `.config/llama.cpp/preset.ini`
- `lclclaude` alias — routes all Claude Code model tiers to local llama.cpp presets
- `lclcodex` alias — runs Codex through the local llama.cpp profile

### WSL tuning (one-time manual step, requires root) - NOT part of `setup.sh`

- Keep idle CPU-resident weights from being paged out

  ```bash
  echo 'vm.swappiness=10' | sudo tee /etc/sysctl.d/99-llama.conf
  sudo sysctl --system
  ```

- Reduces TLB pressure for `load-mode = none` MOE models running on CPU

  ```bash
  printf 'w /sys/kernel/mm/transparent_hugepage/enabled - - - - always\n' \
    | sudo tee /etc/tmpfiles.d/99-llama-thp.conf
  sudo systemd-tmpfiles --create /etc/tmpfiles.d/99-llama-thp.conf
  ```

  Verify while a model is loaded: `grep AnonHugePages /proc/$(pgrep -x llama-server)/smaps_rollup`

- `.wslconfig` (Windows-side)

  ```ini
  [wsl2]
  memory=113GB
  swap=8GB
  guiApplications=false

  [experimental]
  autoMemoryReclaim=gradual
  ```
