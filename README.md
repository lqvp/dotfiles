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

To restore Arch packages from the saved lists:

```sh
sudo pacman -S --needed - < ~/.local/share/chezmoi/packages/pkglist.txt
paru -S --needed - < ~/.local/share/chezmoi/packages/aurlist.txt
```

## What's Included

| Category | Tools / Files | Notes |
| --- | --- | --- |
| **Shell** | `zsh`, `zinit`, `starship` | Deduplicated `PATH`, 24h cached `compinit`, lazy-loaded `nvm`, custom completions in `~/.zsh/completions/` |
| **CLI Integrations** | `eza`, `bat`, `fd`, `rg`, `fzf`, `zoxide`, `dust`, `duf`, `yazi`, `lazygit`, `mise`, `tirith` | `ls`/`cat`/`du`/`df`/`lg` aliases, `fzf` previews (`bat`/`eza`), `y()` wrapper for `yazi` |
| **Terminals** | `ghostty`, `alacritty`, `tmux` | Catppuccin Frappé, `opacity`/`blur` enabled |
| **Editor** | `nvim` | NvChad-based configuration |
| **System & UI** | `btop`, `bottom`, `fastfetch`, `rofi`, `flameshot`, `fontconfig` | System monitors, launcher, fonts |
| **IME** | `fcitx5` | US layout + `sweetime` / `hazkey` |
| **Git** | `.gitconfig`, `git/ignore`, `lazygit` | `git-delta` pager, GPG signing, `gh` credential helper, `zdiff3` conflicts |
| **Packages** | `packages/pkglist.txt`, `packages/aurlist.txt` | Explicitly installed Arch official & AUR package snapshots |

## Key Shell Shortcuts & Aliases

- `ls`, `ll`, `la`, `lt` → `eza` (icons, git status, tree view)
- `cat` → `bat --paging=never` (`batp` for plain output without decorations)
- `du` → `dust` / `df` → `duf`
- `lg` → `lazygit` (with `git-delta` diff view)
- `y` → `yazi` wrapper (changes shell directory on exit)
- `z` / `zi` → `zoxide` smart directory jumping
- `Ctrl-T` / `Alt-C` / `Ctrl-R` → `fzf` + `fd` with `bat` / `eza` previews

## Machine-Local Overrides

Secrets, API keys, and machine-specific environment variables live in `~/.zshrc.local`, which is sourced at the end of `.zshrc` and ignored by `chezmoi` via `.chezmoiignore`.
