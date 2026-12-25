#!/usr/bin/env bash
# Package each addon in this multi-addon repo as its own WowUp zip.
# For every addon this writes:
#   <Addon>-forever.zip            permanent name for /releases/latest/download/
#   <Addon>-<version>-forever.zip  versioned copy of the same archive
# Each zip has <Addon>/ at the archive root.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="${1:-}"
OUT_DIR="${2:-$ROOT/.release}"

# Discover addon folders that contain <Folder>/<Folder>.toc.
# New addons such as LazyHunter are packaged automatically.
ADDONS=()
while IFS= read -r addon_name; do
  ADDONS+=("$addon_name")
done < <(
  find "$ROOT" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' \
    | grep -vE '^\.|scripts$' \
    | sort
)

if [[ -z "$VERSION" ]]; then
  echo "usage: $0 <version> [output-dir]" >&2
  exit 1
fi

# Strip a leading v or addon-v prefix if a tag name was passed through.
VERSION="${VERSION#lazyfishing-v}"
VERSION="${VERSION#lazyguildinvite-v}"
VERSION="${VERSION#lazyhunter-v}"
VERSION="${VERSION#v}"

mkdir -p "$OUT_DIR"
rm -f "$OUT_DIR"/*-forever.zip

FILTERED=()
for addon_name in "${ADDONS[@]}"; do
  if [[ -f "$ROOT/$addon_name/${addon_name}.toc" ]]; then
    FILTERED+=("$addon_name")
  fi
done
ADDONS=("${FILTERED[@]}")

if [[ "${#ADDONS[@]}" -eq 0 ]]; then
  echo "no addon folders with a matching .toc were found" >&2
  exit 1
fi

for addon_name in "${ADDONS[@]}"; do
  addon_dir="$ROOT/$addon_name"
  base_toc="$addon_dir/${addon_name}.toc"
  if [[ ! -f "$base_toc" ]]; then
    echo "missing $base_toc" >&2
    exit 1
  fi

  stage="$(mktemp -d)"
  mkdir -p "$stage/$addon_name"
  tar -C "$addon_dir" \
    --exclude='.git' \
    --exclude='*.zip' \
    --exclude='.DS_Store' \
    -cf - . | tar -C "$stage/$addon_name" -xf -

  versioned_name="${addon_name}-${VERSION}-forever.zip"
  permanent_name="${addon_name}-forever.zip"
  (
    cd "$stage"
    zip -r -X "$OUT_DIR/$versioned_name" "$addon_name" >/dev/null
  )
  cp "$OUT_DIR/$versioned_name" "$OUT_DIR/$permanent_name"
  rm -rf "$stage"

  for zip_path in "$OUT_DIR/$versioned_name" "$OUT_DIR/$permanent_name"; do
    listing="$(unzip -l "$zip_path")"
    if ! grep -q "${addon_name}/${addon_name}.toc" <<<"$listing"; then
      echo "$zip_path is missing ${addon_name}/${addon_name}.toc" >&2
      exit 1
    fi
    if grep -q "${addon_name}/${addon_name}/" <<<"$listing"; then
      echo "$zip_path contains a nested ${addon_name} folder" >&2
      exit 1
    fi
    for other in "${ADDONS[@]}"; do
      if [[ "$other" != "$addon_name" ]] && grep -q "${other}/" <<<"$listing"; then
        echo "$zip_path unexpectedly contains ${other}/" >&2
        exit 1
      fi
    done
  done

  echo "built $OUT_DIR/$permanent_name"
  echo "built $OUT_DIR/$versioned_name"
done
