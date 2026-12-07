# dotfiles

Managed with [chezmoi](https://www.chezmoi.io/).

## Setup on a new machine

```sh
chezmoi init --apply lqvp/dotfiles
```

## Structure

- `private_dot_zshrc`, `dot_zprofile` — Zsh configuration (`zinit`, `starship`, `zoxide`, `fzf`, `eza`, `mise`, `tirith`)
- `dot_zsh/completions/` — Custom Zsh completions (`_zb`, etc.)
- `dot_gitconfig`, `dot_config/git/ignore` — Git configuration & global gitignore
- `dot_config/ghostty/`, `dot_config/alacritty/` — Terminal emulators
- `dot_config/nvim/` — Neovim (NvChad)
- `dot_config/starship.toml`, `dot_config/btop/`, `dot_config/fastfetch/`, `dot_config/rofi/`, `dot_config/fcitx5/`, `dot_config/fontconfig/`, `dot_config/mise/`

Machine-specific environment variables and API keys belong in `~/.zshrc.local` (ignored by chezmoi).
