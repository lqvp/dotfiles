# dotfiles

Personal dotfiles for Arch Linux, managed with [chezmoi](https://www.chezmoi.io/) and styled around **Catppuccin Frappé**.

## Setup

```sh
chezmoi init --apply lqvp/dotfiles
```

To update an existing machine:

```sh
chezmoi update
```

## What's Included

| Category | Tools / Files | Notes |
| --- | --- | --- |
| **Shell** | `zsh`, `zinit`, `starship` | Deduplicated `PATH`, 24h cached `compinit`, custom completions in `~/.zsh/completions/` |
| **CLI Integrations** | `eza`, `bat`, `fd`, `rg`, `fzf`, `zoxide`, `dust`, `duf`, `yazi`, `mise`, `tirith` | `ls`/`cat`/`du`/`df` aliases, `fzf` previews (`bat`/`eza`), `y()` wrapper for `yazi` |
| **Terminals** | `ghostty`, `alacritty` | Catppuccin Frappé, `opacity`/`blur` enabled |
| **Editor** | `nvim` | NvChad-based configuration |
| **System & UI** | `btop`, `bottom`, `fastfetch`, `rofi`, `flameshot`, `fontconfig` | System monitors, launcher, fonts |
| **IME** | `fcitx5` | US layout + `sweetime` / `hazkey` |
| **Git** | `.gitconfig`, `git/ignore` | GPG commit/tag signing, `gh` credential helper |

## Key Shell Shortcuts & Aliases

- `ls`, `ll`, `la`, `lt` → `eza` (icons, git status, tree view)
- `cat` → `bat --paging=never` (`batp` for plain output without decorations)
- `du` → `dust` / `df` → `duf`
- `y` → `yazi` wrapper (changes shell directory on exit)
- `z` / `zi` → `zoxide` smart directory jumping
- `Ctrl-T` / `Alt-C` → `fzf` + `fd` with `bat` / `eza` previews

## Machine-Local Overrides

Secrets, API keys, and machine-specific environment variables live in `~/.zshrc.local`, which is sourced at the end of `.zshrc` and ignored by `chezmoi` via `.chezmoiignore`.
