#!/usr/bin/env bash
# Package every addon folder in this multi-addon repo for WowUp GitHub installs.
# Each zip is named <Addon>-<version>-forever.zip and contains <Addon>/ at the root.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="${1:-}"
OUT_DIR="${2:-$ROOT/.release}"

if [[ -z "$VERSION" ]]; then
  echo "usage: $0 <version> [output-dir]" >&2
  exit 1
fi

# Strip a leading v or addon-v prefix if a tag name was passed through.
VERSION="${VERSION#lazyfishing-v}"
VERSION="${VERSION#v}"

mkdir -p "$OUT_DIR"
rm -f "$OUT_DIR"/*-forever.zip

shopt -s nullglob
found=0
for toc in "$ROOT"/*/*.toc; do
  addon_dir="$(dirname "$toc")"
  addon_name="$(basename "$addon_dir")"
  base_toc="$addon_dir/${addon_name}.toc"
  if [[ ! -f "$base_toc" ]]; then
    continue
  fi
  # Package each addon once, keyed by its primary TOC.
  if [[ "$toc" != "$base_toc" ]]; then
    continue
  fi

  found=1
  stage="$(mktemp -d)"
  mkdir -p "$stage/$addon_name"
  # Copy addon files only; skip local junk.
  tar -C "$addon_dir" \
    --exclude='.git' \
    --exclude='*.zip' \
    --exclude='.DS_Store' \
    -cf - . | tar -C "$stage/$addon_name" -xf -

  zip_name="${addon_name}-${VERSION}-forever.zip"
  (
    cd "$stage"
    zip -r -X "$OUT_DIR/$zip_name" "$addon_name" >/dev/null
  )
  rm -rf "$stage"
  echo "built $OUT_DIR/$zip_name"
done

if [[ "$found" -eq 0 ]]; then
  echo "no addon folders with a matching .toc were found" >&2
  exit 1
fi
