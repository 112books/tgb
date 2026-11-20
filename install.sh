#!/usr/bin/env bash
# Instal·la tgb a la màquina: CLI a ~/tools/tgb, binaris a ~/.local/bin, skill a ~/.claude/skills.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${TGB_HOME:-$HOME/tools/tgb}"
BIN="${TGB_BIN:-$HOME/.local/bin}"
SKILL_DIR="$HOME/.claude/skills/telegram-bridge"

mkdir -p "$DEST" "$BIN" "$SKILL_DIR"
install -m 755 "$SRC/tgb" "$DEST/tgb"
[ -f "$SRC/README.md" ] && install -m 644 "$SRC/README.md" "$DEST/README.md"
[ -f "$SRC/SKILL.md" ] && install -m 644 "$SRC/SKILL.md" "$SKILL_DIR/SKILL.md"
[ -f "$SRC/SKILL.md" ] && install -m 644 "$SRC/SKILL.md" "$DEST/SKILL.md"
ln -sfn "$DEST/tgb" "$BIN/tgb"

echo "tgb instal·lat:"
echo "  programa  $DEST/tgb"
echo "  enllaç    $BIN/tgb"
echo "  skill     $SKILL_DIR/SKILL.md"

case ":$PATH:" in
  *":$BIN:"*) ;;
  *) echo ""; echo "⚠  $BIN no és al PATH. Afegeix-ho al ~/.zshrc:"; echo "   export PATH=\"\$HOME/.local/bin:\$PATH\"" ;;
esac

echo ""
echo "Següents passos:"
echo "  tgb setup          # token de @BotFather + xat"
echo "  tgb doctor         # comprovar"
echo "  tgb hooks install  # avisos automàtics a Claude Code (opcional)"
