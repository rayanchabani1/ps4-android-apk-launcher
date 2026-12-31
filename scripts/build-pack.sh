#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
PAYLOAD_DIR="${1:-$REPO_ROOT/android-payloads}"
OUT_MANIFEST="${2:-$REPO_ROOT/manifest.json}"

mkdir -p "$PAYLOAD_DIR"

if command -v sha256sum >/dev/null 2>&1; then
  HASH_CMD="sha256sum"
elif command -v shasum >/dev/null 2>&1; then
  HASH_CMD="shasum -a 256"
else
  echo "Error: sha256sum or shasum is required." >&2
  exit 1
fi

tmp_file="$(mktemp)"
trap 'rm -f "$tmp_file"' EXIT

json_escape() {
  local s="$1"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  s="${s//$'\n'/\\n}"
  s="${s//$'\r'/\\r}"
  s="${s//$'\t'/\\t}"
  printf '%s' "$s"
}

file_size_bytes() {
  local f="$1"
  if stat -c '%s' "$f" >/dev/null 2>&1; then
    stat -c '%s' "$f"
  else
    stat -f '%z' "$f"
  fi
}

{
  printf '{\n'
  printf '  "target": "PS4 Slim CUH-2016B",\n'
  printf '  "firmware": "13.52",\n'
  printf '  "loader": "GoldHEN v2.4b19.3",\n'
  printf '  "payload_dir": "%s",\n' "$(json_escape "$PAYLOAD_DIR")"
  printf '  "files": [\n'

  first=1
  while IFS= read -r -d '' file; do
    rel_path="${file#"$PAYLOAD_DIR"/}"
    size_bytes="$(file_size_bytes "$file")"
    if [ "$HASH_CMD" = "sha256sum" ]; then
      sha256="$(sha256sum "$file" | awk '{print $1}')"
    else
      sha256="$(shasum -a 256 "$file" | awk '{print $1}')"
    fi

    if [ "$first" -eq 0 ]; then
      printf ',\n'
    fi
    first=0

    printf '    {"path": "%s", "size_bytes": %s, "sha256": "%s"}' \
      "$(json_escape "$rel_path")" \
      "$size_bytes" \
      "$sha256"
  done < <(find "$PAYLOAD_DIR" -type f -print0 | LC_ALL=C sort -z)

  printf '\n  ]\n'
  printf '}\n'
} > "$tmp_file"

mv "$tmp_file" "$OUT_MANIFEST"
echo "Generated manifest: $OUT_MANIFEST"
