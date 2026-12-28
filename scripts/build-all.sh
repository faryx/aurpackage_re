#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/prebuilt/x86_64"
mkdir -p "$OUT"
for dir in "$ROOT"/pkgbuilds/*/; do
    pkg="$(basename "$dir")"
    echo "=== Building $pkg ==="
    (cd "$dir" && makepkg -sf)
    cp -f "$dir"/*.pkg.tar.zst "$OUT/"
done
(cd "$OUT" && rm -f aurpackage_re.db* aurpackage_re.files* && repo-add aurpackage_re.db.tar.gz *.pkg.tar.zst && sha256sum *.pkg.tar.zst > SHA256SUMS)
echo "Done. Built packages are in $OUT"
