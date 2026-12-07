#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
PKG_DIR="${REPO_DIR}/packages"

DRY_RUN=0
DO_MISE=0
DO_UV=0
DO_CARGO=0
DO_GO=0
DO_YAZI=0
ANY_SELECTED=0

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --mise)    DO_MISE=1; ANY_SELECTED=1 ;;
    --uv)      DO_UV=1; ANY_SELECTED=1 ;;
    --cargo)   DO_CARGO=1; ANY_SELECTED=1 ;;
    --go)      DO_GO=1; ANY_SELECTED=1 ;;
    --yazi)    DO_YAZI=1; ANY_SELECTED=1 ;;
    -h|--help)
      echo "Usage: setup-tools.sh [--mise] [--uv] [--cargo] [--go] [--yazi] [--dry-run]"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

if [[ $ANY_SELECTED -eq 0 ]]; then
  DO_MISE=1; DO_UV=1; DO_CARGO=1; DO_GO=1; DO_YAZI=1
fi

FAILED=()

run_step() {
  local label="$1"; shift
  if [[ $DRY_RUN -eq 1 ]]; then
    echo "[dry-run] $*"
    return 0
  fi
  if ! "$@"; then
    echo "[setup-tools] FAILED: ${label}" >&2
    FAILED+=("${label}")
  fi
}

# 1. mise
if [[ $DO_MISE -eq 1 ]] && command -v mise >/dev/null 2>&1; then
  echo "[setup-tools] Syncing mise tools..."
  run_step "mise install" mise install --yes
fi

# 2. uv tools
if [[ $DO_UV -eq 1 ]] && command -v uv >/dev/null 2>&1 && [[ -f "${PKG_DIR}/uv-tools.txt" ]]; then
  echo "[setup-tools] Restoring uv tools..."
  installed_uv="$(uv tool list 2>/dev/null | awk '/^[a-zA-Z0-9_-]+ v/{print $1}')"
  while IFS= read -r pkg; do
    [[ -z "$pkg" || "$pkg" == "#"* ]] && continue
    if grep -Fxq "$pkg" <<< "$installed_uv"; then
      continue
    fi
    run_step "uv:$pkg" uv tool install "$pkg"
  done < "${PKG_DIR}/uv-tools.txt"
fi

# 3. cargo
if [[ $DO_CARGO -eq 1 ]] && command -v cargo >/dev/null 2>&1 && [[ -f "${PKG_DIR}/cargo.txt" ]]; then
  echo "[setup-tools] Restoring cargo crates..."
  installed_cargo="$(cargo install --list 2>/dev/null | awk '/^[a-zA-Z0-9_-]+ v/{print $1}')"
  while IFS= read -r crate; do
    [[ -z "$crate" || "$crate" == "#"* ]] && continue
    if grep -Fxq "$crate" <<< "$installed_cargo"; then
      continue
    fi
    if command -v cargo-binstall >/dev/null 2>&1; then
      run_step "cargo:$crate" cargo binstall -y "$crate"
    else
      run_step "cargo:$crate" cargo install "$crate"
    fi
  done < "${PKG_DIR}/cargo.txt"
fi

# 4. go
if [[ $DO_GO -eq 1 ]] && command -v go >/dev/null 2>&1 && [[ -f "${PKG_DIR}/go.txt" ]]; then
  echo "[setup-tools] Restoring go tools..."
  GO_BIN="${GOPATH:-$HOME/.local/share/go}/bin"
  while IFS= read -r mod; do
    [[ -z "$mod" || "$mod" == "#"* ]] && continue
    bin_name="$(basename "${mod%/v[0-9]*}")"
    if [[ -x "${GO_BIN}/${bin_name}" ]]; then
      continue
    fi
    run_step "go:$mod" go install "${mod}@latest"
  done < "${PKG_DIR}/go.txt"
fi

# 5. yazi plugins
if [[ $DO_YAZI -eq 1 ]] && command -v ya >/dev/null 2>&1; then
  echo "[setup-tools] Installing yazi plugins..."
  run_step "ya pkg install" ya pkg install
fi

if [[ ${#FAILED[@]} -gt 0 ]]; then
  echo "[setup-tools] Completed with ${#FAILED[@]} failure(s): ${FAILED[*]}" >&2
  exit 1
fi

echo "[setup-tools] Complete."
