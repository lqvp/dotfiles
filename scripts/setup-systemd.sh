#!/usr/bin/env bash
set -euo pipefail

DRY_RUN=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    -h|--help)
      echo "Usage: setup-systemd.sh [--dry-run]"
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

if ! command -v systemctl >/dev/null 2>&1 || ! systemctl --user show-environment >/dev/null 2>&1; then
  echo "[setup-systemd] systemd user session not available; skipping." >&2
  exit 0
fi

TIMERS=(
  dotfiles-snapshot.timer
  dsh-backup.timer
  dsh-sessions-backup.timer
)

echo "[setup-systemd] Reloading user systemd daemon..."
run systemctl --user daemon-reload

for timer in "${TIMERS[@]}"; do
  if [[ -f "${HOME}/.config/systemd/user/${timer}" ]]; then
    echo "[setup-systemd] Enabling ${timer}..."
    run systemctl --user enable --now "${timer}"
  else
    echo "[setup-systemd] Unit not found: ${timer} (run `chezmoi apply` first)." >&2
  fi
done

echo "[setup-systemd] Complete."
