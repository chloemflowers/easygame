#!/usr/bin/env bash
set -euo pipefail

SKILL_NAME="easygame"
LEGACY_SKILL_NAME="ai-minigame-publisher"
REPO="${REPO:-chloemflowers/easygame}"
BRANCH="${BRANCH:-main}"
PROXY="${GITHUB_PROXY:-}"
if [ -n "$PROXY" ]; then
  PROXY="${PROXY%/}/"
fi

SOURCE_DIR=""
TEMP_DIR=""

cleanup() {
  if [ -n "$TEMP_DIR" ] && [ -d "$TEMP_DIR" ]; then
    rm -rf "$TEMP_DIR"
  fi
}
trap cleanup EXIT

if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  if [ -f "$SCRIPT_DIR/.agents/skills/$SKILL_NAME/SKILL.md" ]; then
    SOURCE_DIR="$SCRIPT_DIR/.agents/skills/$SKILL_NAME"
  fi
fi

if [ -z "$SOURCE_DIR" ]; then
  TEMP_DIR="$(mktemp -d)"
  URL="${PROXY}https://github.com/$REPO/archive/refs/heads/$BRANCH.tar.gz"
  echo "Downloading $URL ..."
  if ! curl -fsSL --connect-timeout 20 --max-time 60 "$URL" | tar -xz -C "$TEMP_DIR"; then
    echo "Archive download failed; trying git clone fallback..." >&2
    if command -v git >/dev/null 2>&1; then
      git clone --depth 1 --branch "$BRANCH" "${PROXY}https://github.com/$REPO.git" "$TEMP_DIR/cloned"
    else
      echo "Error: download failed. Set GITHUB_PROXY or git clone manually and run ./install.sh." >&2
      exit 1
    fi
  fi
  SOURCE_DIR="$(find "$TEMP_DIR" -maxdepth 4 -type d -path "*/.agents/skills/$SKILL_NAME" | head -n 1)"
  if [ -z "$SOURCE_DIR" ] || [ ! -f "$SOURCE_DIR/SKILL.md" ]; then
    echo "Error: failed to locate .agents/skills/$SKILL_NAME in archive." >&2
    exit 1
  fi
fi

TARGETS=("$HOME/.agents/skills")
if [ -d "$HOME/.claude" ]; then
  TARGETS+=("$HOME/.claude/skills")
fi

for BASE in "${TARGETS[@]}"; do
  mkdir -p "$BASE"
  LEGACY_DEST="$BASE/$LEGACY_SKILL_NAME"
  if [ -d "$LEGACY_DEST" ]; then
    rm -rf "$LEGACY_DEST"
    echo "[Migrated] Removed legacy '$LEGACY_SKILL_NAME' -> upgraded to '$SKILL_NAME'"
  fi
  DEST="$BASE/$SKILL_NAME"
  rm -rf "$DEST"
  cp -R "$SOURCE_DIR" "$DEST"
  echo "[OK] Installed '$SKILL_NAME' -> $DEST"
done

MAIN_SCRIPT="$HOME/.agents/skills/$SKILL_NAME/scripts/publish.mjs"
DEFAULT_WS="$HOME/easygame-workspace"

echo ""
echo "Done! EasyGame (formerly ai-minigame-publisher) is installed."
echo "  Workspace : $DEFAULT_WS"
echo "  Manual run: node \"$MAIN_SCRIPT\" studio --workspace \"$DEFAULT_WS\""

if [ "${NO_OPEN_STUDIO:-0}" != "1" ] && [ "${CI:-false}" != "true" ]; then
  if command -v node >/dev/null 2>&1; then
    if curl -fsS --max-time 2 http://127.0.0.1:4173/api/state >/dev/null 2>&1; then
      echo "[OK] EasyGame Studio is already running -> http://127.0.0.1:4173"
      if command -v open >/dev/null 2>&1; then open "http://127.0.0.1:4173" >/dev/null 2>&1 || true
      elif command -v xdg-open >/dev/null 2>&1; then xdg-open "http://127.0.0.1:4173" >/dev/null 2>&1 || true
      fi
    else
      mkdir -p "$DEFAULT_WS"
      echo "[OK] Launching EasyGame Visual Studio in background (set NO_OPEN_STUDIO=1 to skip)..."
      nohup node "$MAIN_SCRIPT" studio --workspace "$DEFAULT_WS" >/tmp/easygame-studio.log 2>&1 &
      disown >/dev/null 2>&1 || true
      echo "  Studio URL: http://127.0.0.1:4173  (log: /tmp/easygame-studio.log)"
    fi
  else
    echo "[TIP] Node.js 18+ not found. Install from https://nodejs.org/ then run start-studio.command."
  fi
fi
