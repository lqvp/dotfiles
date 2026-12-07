# dotfiles

Personal dotfiles for Arch Linux, managed with [chezmoi](https://www.chezmoi.io/) and styled around **Catppuccin Frappé**.

## Setup (New Machine)

1. Place your `age` identity key at `~/.age/chezmoi.key` (mode `600`) so encrypted files can be decrypted.
2. Apply dotfiles with chezmoi (this also auto-enables user systemd timers on Linux via `run_onchange_`):

```sh
chezmoi init --apply lqvp/dotfiles
```

3. Bootstrap Arch packages, CLI tools, and systemd timers via the modular setup scripts:

```sh
# Full bootstrap (Arch packages + paru + CLI tools + systemd)
~/.local/share/chezmoi/scripts/setup.sh --all

# Or run individual phases (supports --dry-run)
~/.local/share/chezmoi/scripts/setup.sh --arch
~/.local/share/chezmoi/scripts/setup.sh --tools
~/.local/share/chezmoi/scripts/setup.sh --dsh
~/.local/share/chezmoi/scripts/setup.sh --systemd
```

To update an existing machine:

```sh
chezmoi update
```

## What's Included

| Category | Tools / Files | Notes |
| --- | --- | --- |
| **Shell** | `zsh`, `zinit`, `starship`, `mise` | Deduplicated `PATH`, XDG history/cache, 24h cached+`zcompile` `compinit`, `fzf-tab` / `fast-syntax-highlighting` / `zsh-autosuggestions` / `zsh-completions` / `zsh-autopair` (turbo) |
| **CLI Integrations** | `eza`, `bat`, `fd`, `rg`, `fzf`, `zoxide`, `dust`, `duf`, `yazi`, `lazygit`, `tirith` | `ls`/`cat`/`du`/`df`/`lg` aliases, `fzf` previews (`bat`/`eza`), `y()` wrapper for `yazi` |
| **Terminals** | `ghostty`, `alacritty`, `tmux` | Catppuccin Frappé, `opacity`/`blur` enabled, Alacritty theme via `.chezmoiexternal.toml` |
| **Editor** | `nvim` | NvChad-based configuration |
| **System & UI** | `btop`, `bottom`, `fastfetch`, `rofi`, `flameshot`, `fontconfig` | System monitors, launcher, fonts |
| **IME** | `fcitx5` | US layout + `sweetime` / `hazkey` |
| **Git** | `.gitconfig`, `git/ignore`, `lazygit` | `git-delta` pager, GPG signing, `gh` credential helper, `zdiff3` conflicts |
| **Bootstrap & Snapshots** | `scripts/setup*.sh`, `packages/*.txt`, `dotfiles-snapshot`, `systemd/user` | Modular Arch/tool setup scripts + weekly auto-snapshot for pacman, AUR, `cargo`, `go`, `uv`, and `mise` |

## Key Shell Shortcuts & Aliases

- `ls`, `ll`, `la`, `lt` → `eza` (icons, git status, tree view)
- `cat` → `bat --paging=never` (`batp` for plain output without decorations)
- `du` → `dust` / `df` → `duf`
- `lg` → `lazygit` (with `git-delta` diff view)
- `y` → `yazi` wrapper (changes shell directory on exit)
- `z` / `zi` → `zoxide` smart directory jumping
- `Ctrl-T` / `Alt-C` / `Ctrl-R` → `fzf` + `fd` with `bat` / `eza` previews

## Secrets & Machine-Local Overrides

Secrets, API keys, and machine-specific environment variables live in `~/.zshrc.local`, which is sourced at the end of `.zshrc` and stored encrypted in this repository via `age` (`encrypted_private_dot_zshrc.local.age`). The chezmoi encryption configuration is bootstrapped automatically from `.chezmoi.toml.tmpl`.
