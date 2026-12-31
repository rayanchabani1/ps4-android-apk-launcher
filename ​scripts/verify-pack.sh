cat <<'EOF' > scripts/verify-pack.sh
#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
PAYLOAD_DIR="${1:-$REPO_ROOT/android-payloads}"
MANIFEST_FILE="${2:-$REPO_ROOT/manifest.json}"

if [ ! -f "$MANIFEST_FILE" ]; then
  echo "Error: manifest not found at $MANIFEST_FILE" >&2
  exit 1
fi

python3 - "$PAYLOAD_DIR" "$MANIFEST_FILE" <<'PY'
import hashlib, json, os, sys
payload_dir, manifest_path = sys.argv[1], sys.argv[2]
with open(manifest_path, "r", encoding="utf-8") as f:
    data = json.load(f)
files = data.get("files", [])
if not isinstance(files, list):
    sys.exit("Error: invalid 'files' list in manifest.")
if not files:
    print("[OK] Manifest is valid (0 payload files).\nPack verification passed.")
    sys.exit(0)
failures = 0
for entry in files:
    rel = entry.get("path", "")
    expected = entry.get("sha256", "").lower()
    full = os.path.join(payload_dir, rel)
    if not os.path.isfile(full):
        print(f"[FAIL] Missing file: {rel}", file=sys.stderr)
        failures += 1
        continue
    h = hashlib.sha256()
    with open(full, "rb") as fp:
        for chunk in iter(lambda: fp.read(1024 * 1024), b""):
            h.update(chunk)
    if h.hexdigest().lower() != expected:
        print(f"[FAIL] SHA-256 mismatch: {rel}", file=sys.stderr)
        failures += 1
    else:
        print(f"[OK] {rel}")
if failures:
    sys.exit(f"Pack verification failed ({failures} error(s)).")
print("Pack verification passed.")
PY
EOF
chmod +x scripts/verify-pack.sh
git add scripts/verify-pack.sh
git commit -m "feat: add scripts/verify-pack.sh"
git push origin main
