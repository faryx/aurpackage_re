#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT/prebuilt/x86_64"
sha256sum -c SHA256SUMS
if command -v yay &>/dev/null; then
    yay -U --needed *.pkg.tar.zst
else
    sudo pacman -U --needed *.pkg.tar.zst
fi
