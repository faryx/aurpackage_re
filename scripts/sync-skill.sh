#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST="${1:-$HOME/.agents/skills/android-reverse-engineering}"
mkdir -p "$(dirname "$DEST")"
rm -rf "$DEST"
cp -a "$ROOT/skills/android-reverse-engineering" "$DEST"
echo "Synced android-reverse-engineering skill to $DEST"
