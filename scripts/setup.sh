#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  cat <<'EOF'
Usage: setup.sh [OPTIONS]

Modular environment bootstrap for Arch Linux dotfiles.

Options:
  --all        Run all setup phases (arch -> tools -> dsh -> systemd)
  --arch       Install Arch official/AUR packages (paru) and set zsh as default shell
  --tools      Restore language/CLI tools (mise, uv, cargo, go, yazi plugins)
  --dsh        Clone/update lqvp/dsh-backup (auto-restores if ~/.dsh is missing)
  --systemd    Reload and enable user systemd timers
  --dry-run    Show what would be executed without making changes
  -h, --help   Show this help message

Examples:
  ./scripts/setup.sh --all
  ./scripts/setup.sh --arch --systemd
  ./scripts/setup.sh --dsh --dry-run
EOF
}

if [[ $# -eq 0 ]]; then
  usage
  exit 0
fi

DO_ARCH=0
DO_TOOLS=0
DO_DSH=0
DO_SYSTEMD=0
EXTRA_ARGS=()

for arg in "$@"; do
  case "$arg" in
    --all)
      DO_ARCH=1
      DO_TOOLS=1
      DO_DSH=1
      DO_SYSTEMD=1
      ;;
    --arch)    DO_ARCH=1 ;;
    --tools)   DO_TOOLS=1 ;;
    --dsh)     DO_DSH=1 ;;
    --systemd) DO_SYSTEMD=1 ;;
    --dry-run) EXTRA_ARGS+=(--dry-run) ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ $DO_ARCH -eq 1 ]]; then
  if [[ -f /etc/arch-release ]]; then
    "${SCRIPT_DIR}/setup-arch.sh" "${EXTRA_ARGS[@]}"
  else
    echo "[setup] Skipping setup-arch.sh (not Arch Linux)."
  fi
fi

if [[ $DO_TOOLS -eq 1 ]]; then
  "${SCRIPT_DIR}/setup-tools.sh" "${EXTRA_ARGS[@]}"
fi

if [[ $DO_DSH -eq 1 ]]; then
  "${SCRIPT_DIR}/setup-dsh.sh" "${EXTRA_ARGS[@]}"
fi

if [[ $DO_SYSTEMD -eq 1 ]]; then
  "${SCRIPT_DIR}/setup-systemd.sh" "${EXTRA_ARGS[@]}"
fi

echo "[setup] Done."
