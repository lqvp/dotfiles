#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
PKG_DIR="${REPO_DIR}/packages"
DRY_RUN=0

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    -h|--help)
      echo "Usage: setup-arch.sh [--dry-run]"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

run() {
  if [[ $DRY_RUN -eq 1 ]]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

if ! command -v pacman >/dev/null 2>&1; then
  echo "[setup-arch] pacman not found; skipping." >&2
  exit 1
fi

echo "[setup-arch] Installing base-devel & git if missing..."
run sudo pacman -S --needed --noconfirm base-devel git

# Install paru if missing
if ! command -v paru >/dev/null 2>&1; then
  echo "[setup-arch] Installing paru (AUR helper)..."
  if [[ $DRY_RUN -eq 1 ]]; then
    echo "[dry-run] git clone https://aur.archlinux.org/paru.git && makepkg -si --noconfirm"
  else
    tmp_dir="$(mktemp -d)"
    trap 'rm -rf "$tmp_dir"' EXIT
    git clone https://aur.archlinux.org/paru.git "${tmp_dir}/paru"
    (cd "${tmp_dir}/paru" && makepkg -si --noconfirm)
  fi
fi

# Official packages (filter against currently available repo packages so stale names don't abort)
if [[ -f "${PKG_DIR}/pkglist.txt" ]]; then
  mapfile -t available_pkgs < <(comm -12 <(sort -u "${PKG_DIR}/pkglist.txt") <(pacman -Ssq | sort -u))
  mapfile -t missing_pkgs < <(comm -23 <(sort -u "${PKG_DIR}/pkglist.txt") <(pacman -Ssq | sort -u))

  if [[ ${#missing_pkgs[@]} -gt 0 ]]; then
    echo "[setup-arch] Skipping ${#missing_pkgs[@]} package(s) not in current official repos: ${missing_pkgs[*]}"
  fi
  if [[ ${#available_pkgs[@]} -gt 0 ]]; then
    echo "[setup-arch] Installing ${#available_pkgs[@]} official packages..."
    run sudo pacman -S --needed --noconfirm "${available_pkgs[@]}"
  fi
fi

# AUR packages
if [[ -f "${PKG_DIR}/aurlist.txt" ]] && command -v paru >/dev/null 2>&1; then
  mapfile -t aur_pkgs < <(grep -Ev '^\s*(#|$)' "${PKG_DIR}/aurlist.txt")
  if [[ ${#aur_pkgs[@]} -gt 0 ]]; then
    echo "[setup-arch] Installing ${#aur_pkgs[@]} AUR packages via paru..."
    run paru -S --needed --noconfirm "${aur_pkgs[@]}"
  fi
fi

# Set zsh as default shell
if command -v zsh >/dev/null 2>&1; then
  zsh_path="$(command -v zsh)"
  if [[ "${SHELL:-}" != "${zsh_path}" ]]; then
    echo "[setup-arch] Changing default shell to ${zsh_path}..."
    run chsh -s "${zsh_path}"
  fi
fi

echo "[setup-arch] Complete."
