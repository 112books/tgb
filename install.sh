#!/usr/bin/env bash
# Instal·la tgb 2.0: CLI a ~/tools/tgb, enllaç a ~/.local/bin, skill global i dimoni.
#
#   bash install.sh                     instal·la i activa el dimoni
#   TGB_NO_DAEMON=1 bash install.sh     només el CLI
#   TGB_CREATE_REPOS=1 bash install.sh  a més, crea/renombra els repos a GitHub
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${TGB_HOME:-$HOME/tools/tgb}"
BIN="${TGB_BIN:-$HOME/.local/bin}"
SKILL_DIR="$HOME/.claude/skills/telegram-bridge"

mkdir -p "$DEST" "$BIN" "$SKILL_DIR"
install -m 755 "$SRC/tgb" "$DEST/tgb"
install -m 644 "$SRC/README.md" "$DEST/README.md"
install -m 644 "$SRC/SKILL.md" "$DEST/SKILL.md"
install -m 644 "$SRC/SKILL.md" "$SKILL_DIR/SKILL.md"
ln -sfn "$DEST/tgb" "$BIN/tgb"

echo "tgb 2.0 instal·lat"
echo "  programa  $DEST/tgb"
echo "  enllaç    $BIN/tgb"
echo "  skill     $SKILL_DIR/SKILL.md"

case ":$PATH:" in
  *":$BIN:"*) ;;
  *) echo ""; echo "⚠  $BIN no és al PATH:  export PATH=\"\$HOME/.local/bin:\$PATH\"" ;;
esac

TGB="$DEST/tgb"
"$TGB" --version

if [ "${TGB_CREATE_REPOS:-0}" = "1" ] && command -v gh >/dev/null 2>&1; then
  echo ""
  echo "— repositoris —"
  ( cd "$DEST" && git rev-parse --git-dir >/dev/null 2>&1 || git init -q -b main )
  ( cd "$DEST" && git add -A && git commit -q -m "feat: tgb 2.0 — enrutament per projecte" 2>/dev/null || true )
  gh repo view 112books/tgb >/dev/null 2>&1 || gh repo create 112books/tgb --public \
     --description "Pont Telegram per a agents: avisos, preguntes i ordres des del mòbil, amb diversos projectes" \
     --source "$DEST" --push
  gh repo view 112books/tgb-tasques >/dev/null 2>&1 && gh repo rename tgb-estat -R 112books/tgb-tasques --yes || true
fi

if [ "${TGB_NO_DAEMON:-0}" != "1" ]; then
  echo ""
  echo "— dimoni —"
  "$TGB" daemon install || echo "(no s'ha pogut instal·lar el dimoni; pots fer tgb daemon start)"
fi

echo ""
echo "Fet. Comprova-ho amb:  tgb doctor"
