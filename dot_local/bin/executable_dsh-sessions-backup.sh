#!/usr/bin/env bash
# セッション履歴を週次で tar.zst にまとめ、直近N世代を Google Drive とローカルに残す。
# 世代数はセッション総量に応じて自動で減らす（1GB未満=4、5GB未満=2、それ以上=1）。
set -euo pipefail
export PATH=/usr/local/bin:/usr/bin:/bin

H="${HOME}"
DEST="${H}/backups/dsh-sessions"
LOG="${H}/backups/dsh-backup.log"
STAMP="$(date '+%F')"
OUT="${DEST}/sessions-${STAMP}.tar.zst"

log() { printf '%s %s\n' "$(date '+%F %T')" "$*" >>"$LOG"; }

# セッション総量に応じて世代数を自動調整する（肥大化でアップロードが重くならないように）
TOTAL_MB="$(du -sm "$H/.dsh/sessions" 2>/dev/null | cut -f1)"
if   [ "${TOTAL_MB:-0}" -lt 1024 ]; then KEEP=4
elif [ "${TOTAL_MB:-0}" -lt 5120 ]; then KEEP=2
else KEEP=1; fi
log "開始: 総量 ${TOTAL_MB}MB / 保持 ${KEEP}世代"

mkdir -p "$DEST"
exec 9>"${H}/backups/.dsh-sessions.lock"
flock -n 9 || { log "skip: 実行中"; exit 0; }

if [ -f "$OUT" ]; then
  log "既存: $(basename "$OUT")"
else
  tar -C "$H/.dsh" -I 'zstd -19 -T0' -cf "$OUT" --exclude='session.lock' sessions
  log "作成: $(basename "$OUT") $(du -h "$OUT" | cut -f1)"
fi

# ローカルの世代管理
ls -1t "$DEST"/sessions-*.tar.zst 2>/dev/null | tail -n +$((KEEP + 1)) | xargs -r rm -f
log "保持: $(ls -1 "$DEST"/sessions-*.tar.zst 2>/dev/null | wc -l) 世代"

# Google Drive へアップロード（KEEP世代まで）
GDRIVE_FID_FILE="${H}/.config/dsh-backup/gdrive-folder-id"
if command -v gdrive >/dev/null 2>&1 && [ -f "$GDRIVE_FID_FILE" ]; then
  FID="$(cat "$GDRIVE_FID_FILE")"
  if gdrive files list --parent "$FID" --max 200 --skip-header --full-name 2>/dev/null \
       | awk '{print $2}' | grep -qx "$(basename "$OUT")"; then
    log "gdrive 既存: $(basename "$OUT")"
  else
    if gdrive files upload --parent "$FID" "$OUT" >/dev/null 2>>"$LOG"; then
      log "gdrive アップロード: $(basename "$OUT")"
    else
      log "error: gdrive アップロード失敗"
    fi
  fi
  # 古いファイルを削除（名前の日付で降順ソートし、KEEP世代より古いものを消す）
  gdrive files list --parent "$FID" --max 200 --skip-header --full-name 2>/dev/null \
    | awk '$2 ~ /^sessions-[0-9][0-9-]*\.tar\.zst$/ {print $2"\t"$1}' \
    | sort -r | tail -n +$((KEEP + 1)) | cut -f2 \
    | while read -r old; do
        gdrive files delete "$old" >/dev/null 2>&1 && log "gdrive 削除: $old"
      done
else
  log "warn: gdrive 未設定のためアップロードをスキップ"
fi
