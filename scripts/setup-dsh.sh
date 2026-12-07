#!/usr/bin/env bash
set -euo pipefail

REPO_URL="git@github.com:lqvp/dsh-backup.git"
BACKUP_DIR="${HOME}/backups/dsh"
DSH_DIR="${HOME}/.dsh"
AGENTS_DIR="${HOME}/.agents"
KEY_FILE="${HOME}/.age/dsh.key"

DRY_RUN=0
RESTORE=0

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --restore) RESTORE=1 ;;
    -h|--help)
      cat <<'EOF'
Usage: setup-dsh.sh [--restore] [--dry-run]

Clones or updates lqvp/dsh-backup into ~/backups/dsh.
With --restore (or automatically if ~/.dsh does not exist), restores config,
skills, and decrypts credentials.age when ~/.age/dsh.key is present.
EOF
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

# 1. Clone or update dsh-backup repo
if [[ -d "${BACKUP_DIR}/.git" ]]; then
  echo "[setup-dsh] Updating ${BACKUP_DIR}..."
  run git -C "${BACKUP_DIR}" pull --ff-only
else
  echo "[setup-dsh] Cloning ${REPO_URL} -> ${BACKUP_DIR}..."
  run mkdir -p "$(dirname "${BACKUP_DIR}")"
  run git clone "${REPO_URL}" "${BACKUP_DIR}"
fi

# Auto-restore on fresh machine if ~/.dsh doesn't exist yet
if [[ ! -d "${DSH_DIR}" ]]; then
  RESTORE=1
fi

if [[ $RESTORE -eq 1 ]]; then
  echo "[setup-dsh] Restoring ~/.dsh and ~/.agents/skills from ${BACKUP_DIR}..."
  run mkdir -p "${DSH_DIR}/profiles/web" "${DSH_DIR}/profiles/desktop" "${AGENTS_DIR}/skills"

  for f in AGENTS.md remote-access-config.json remote-access-url.txt \
           remote-web-ui-devices.json remote-web-ui-relay-bridge.json \
           settings.yaml settings.json; do
    [[ -f "${BACKUP_DIR}/${f}" ]] && run rsync -a "${BACKUP_DIR}/${f}" "${DSH_DIR}/"
  done

  for p in web desktop; do
    for f in cordis.yml cordis.patch.yml package.json pnpm-lock.yaml pnpm-workspace.yaml; do
      [[ -f "${BACKUP_DIR}/profiles/${p}/${f}" ]] && run rsync -a "${BACKUP_DIR}/profiles/${p}/${f}" "${DSH_DIR}/profiles/${p}/"
    done
  done

  for d in certs hooks knowledge mobile-access dsh-mobile-maxxing remote-mobile remote-web-ui-registry skills; do
    [[ -d "${BACKUP_DIR}/${d}" ]] && run rsync -a "${BACKUP_DIR}/${d}/" "${DSH_DIR}/${d}/"
  done

  if [[ -d "${BACKUP_DIR}/agents-skills" ]]; then
    run rsync -a "${BACKUP_DIR}/agents-skills/" "${AGENTS_DIR}/skills/"
  fi

  if [[ -f "${BACKUP_DIR}/credentials.age" ]]; then
    if [[ -f "${KEY_FILE}" ]]; then
      echo "[setup-dsh] Decrypting credentials.age into ${DSH_DIR}..."
      if [[ $DRY_RUN -eq 1 ]]; then
        echo "[dry-run] age -d -i ${KEY_FILE} ${BACKUP_DIR}/credentials.age | tar -C ${DSH_DIR} -xf -"
      else
        age -d -i "${KEY_FILE}" "${BACKUP_DIR}/credentials.age" | tar -C "${DSH_DIR}" -xf -
      fi
    else
      echo "[setup-dsh] Skipping credentials.age decryption (${KEY_FILE} not found)." >&2
    fi
  fi
else
  echo "[setup-dsh] ~/.dsh already exists; skipped overwrite (pass --restore to restore)."
fi

echo "[setup-dsh] Complete."
