#!/usr/bin/env bash
# claude-token-pack installer
# Forrás: github.com/[te]/claude-token-pack
# Benchmark: 50-65% token megtakarítás

set -e

PACK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

echo "Claude Token Pack telepítő"
echo "=========================="
echo ""

# 1. Könyvtárak
mkdir -p "$CLAUDE_DIR/hooks"
mkdir -p "$CLAUDE_DIR/skills/caveman"
mkdir -p "$CLAUDE_DIR/agents"

# 2. Hook script
cp "$PACK_DIR/hooks/bash-filter.sh" "$CLAUDE_DIR/hooks/bash-filter.sh"
chmod +x "$CLAUDE_DIR/hooks/bash-filter.sh"
echo "✓ hooks/bash-filter.sh"

# 3. Caveman skill
cp "$PACK_DIR/skills/caveman/SKILL.md" "$CLAUDE_DIR/skills/caveman/SKILL.md"
echo "✓ skills/caveman"

# 4. Researcher agent
cp "$PACK_DIR/agents/researcher.yaml" "$CLAUDE_DIR/agents/researcher.yaml"
echo "✓ agents/researcher.yaml"

# 5. settings.json — merge a meglévőbe, ne írja felül
SETTINGS="$CLAUDE_DIR/settings.json"

if [ ! -f "$SETTINGS" ]; then
  cp "$PACK_DIR/settings.json" "$SETTINGS"
  echo "✓ settings.json (új)"
else
  # jq-val merge-eljük ha van jq, egyébként figyelmeztetés
  if command -v jq &>/dev/null; then
    TMP=$(mktemp)
    jq -s '.[0] * .[1]' "$SETTINGS" "$PACK_DIR/settings.json" > "$TMP"
    mv "$TMP" "$SETTINGS"
    echo "✓ settings.json (merge-elve a meglévőbe)"
  else
    echo ""
    echo "⚠ settings.json meglévő fájl, jq nincs telepítve a merge-hez."
    echo "  Kézzel add hozzá a következő kulcsokat a $SETTINGS fájlhoz:"
    echo ""
    cat "$PACK_DIR/settings.json"
    echo ""
  fi
fi

# 6. .claudeignore template a jelenlegi mappába (opcionális)
if [ ! -f ".claudeignore" ]; then
  cp "$PACK_DIR/.claudeignore.template" ".claudeignore"
  echo "✓ .claudeignore (jelenlegi mappába)"
else
  echo "- .claudeignore már létezik, kihagyva"
fi

echo ""
echo "Kész! Indítsd újra a Claude Code-ot."
echo ""
echo "Parancsok:"
echo "  /caveman     → tömör mód be"
echo "  /usage       → token használat"
echo "  /compact     → manuális tömörítés (használd 70%-nál)"
