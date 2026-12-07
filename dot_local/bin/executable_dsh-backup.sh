#!/usr/bin/env bash
# DSH の設定を ~/backups/dsh に同期し、git でコミット・push する。
# 呼び出し: ~/.local/bin/dsh-backup.sh [--no-push]
set -euo pipefail
export PATH=/usr/local/bin:/usr/bin:/bin

H="${HOME}"
SRC="${H}/.dsh"
AG="${H}/.agents"
DST="${H}/backups/dsh"
KEY="${H}/.age/dsh.key"
LOG="${H}/backups/dsh-backup.log"
PUSH=1
[ "${1:-}" = "--no-push" ] && PUSH=0

log() { printf '%s %s\n' "$(date '+%F %T')" "$*" >>"$LOG"; }

# 二重起動を防ぐ
mkdir -p "${H}/backups"
exec 9>"${H}/backups/.dsh-backup.lock"
flock -n 9 || { log "skip: 実行中"; exit 0; }

mkdir -p "$DST/profiles/web" "$DST/profiles/desktop"

# --- 単一ファイル ---
for f in AGENTS.md remote-access-config.json remote-access-url.txt \
         remote-web-ui-devices.json remote-web-ui-relay-bridge.json; do
  [ -f "${SRC}/${f}" ] && rsync -a --copy-links "${SRC}/${f}" "${DST}/"
done
for f in settings.yaml settings.json; do
  [ -f "${SRC}/${f}" ] && rsync -a --copy-links "${SRC}/${f}" "${DST}/"
done
for p in web desktop; do
  for f in cordis.yml cordis.patch.yml package.json pnpm-lock.yaml pnpm-workspace.yaml; do
    if [ -f "${SRC}/profiles/${p}/${f}" ]; then
      rsync -a --copy-links "${SRC}/profiles/${p}/${f}" "${DST}/profiles/${p}/"
    fi
  done
done

# --- ディレクトリ（ミラー） ---
for d in certs hooks knowledge mobile-access dsh-mobile-maxxing remote-mobile remote-web-ui-registry skills; do
  if [ -d "${SRC}/${d}" ]; then
    rsync -a --delete --delete-excluded --copy-links --exclude='logs/' --exclude='*.log' --exclude='*.log.*' \
      "${SRC}/${d}/" "${DST}/${d}/"
  fi
done
if [ -d "${AG}/skills" ]; then
  rsync -a --delete --delete-excluded --copy-links --exclude='logs/' --exclude='*.log' \
    "${AG}/skills/" "${DST}/agents-skills/"
fi

# --- 秘密情報を age で暗号化 ---
if [ -f "$KEY" ]; then
  PUB="$(age-keygen -y "$KEY")"
  (
    cd "$SRC"
    files=()
    for f in .credentials.yaml remote-access-secret; do [ -f "$f" ] && files+=("$f"); done
    if [ ${#files[@]} -gt 0 ]; then
      # 平文が変わっていなければ再暗号化しない（age は毎回ランダムなので差分が出てしまう）
      TMP="$(mktemp)"
      tar -cf "$TMP" "${files[@]}"
      NEW="$(sha256sum "$TMP" | cut -d' ' -f1)"
      OLD="$(cat "${DST}/credentials.sha256" 2>/dev/null || true)"
      if [ "$NEW" != "$OLD" ]; then
        age -r "$PUB" -o "${DST}/credentials.age.tmp" "$TMP"
        mv "${DST}/credentials.age.tmp" "${DST}/credentials.age"
        printf '%s\n' "$NEW" >"${DST}/credentials.sha256"
        log "credentials: 更新"
      fi
      rm -f "$TMP"
    fi
  )
else
  log "warn: ${KEY} が無いので credentials.age を作れない"
fi

# --- git ---
cd "$DST"
git add -A
if git diff --cached --quiet; then
  log "変更なし"
else
  git commit -q -m "chore: backup $(date '+%F %H:%M')"
  log "commit: $(git log -1 --oneline)"
fi

# 未プッシュのコミットがあれば再送も含めて push
if [ "$PUSH" = "1" ] && git remote get-url origin >/dev/null 2>&1; then
  ahead="$(git rev-list --count '@{u}..HEAD' 2>/dev/null || echo 1)"
  if [ "$ahead" -gt 0 ]; then
    if git push -q origin HEAD 2>>"$LOG"; then
      log "push 完了"
    else
      log "error: push 失敗（ローカルにはコミット済み、次回再試行）"
    fi
  fi
fi
