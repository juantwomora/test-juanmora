#!/usr/bin/env bash
# verify.sh — gate check for retro-riot (pure HTML/JS, no build step)
# Exit 0 = pass. Exit 1 = fail.
set -euo pipefail

REPO_ROOT="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
HTML="$REPO_ROOT/retro-riot/index.html"

# 1. File must exist and be non-empty
if [ ! -s "$HTML" ]; then
  echo "FAIL: retro-riot/index.html is missing or empty" >&2
  exit 1
fi

# 2. Basic structure checks
if ! grep -q '<!DOCTYPE html>' "$HTML"; then
  echo "FAIL: missing DOCTYPE" >&2; exit 1
fi
if ! grep -q '<script' "$HTML"; then
  echo "FAIL: no script tags found" >&2; exit 1
fi

# 3. JS syntax check via Node (if available)
if command -v node >/dev/null 2>&1; then
  node --input-type=module /dev/null 2>/dev/null || true
  # Extract inline scripts and check each for parse errors
  python3 - "$HTML" <<'PY'
import sys, re, subprocess, tempfile, os
html = open(sys.argv[1], encoding="utf-8").read()
scripts = re.findall(r'<script(?![^>]*src=)[^>]*>(.*?)</script>', html, re.DOTALL)
for i, src in enumerate(scripts):
    src = src.strip()
    if not src:
        continue
    with tempfile.NamedTemporaryFile(suffix=".js", mode="w", delete=False, encoding="utf-8") as f:
        f.write(src); fname = f.name
    try:
        r = subprocess.run(["node", "--check", fname], capture_output=True)
        if r.returncode != 0:
            msg = r.stderr.decode().replace(fname, f"<script #{i+1}>")
            print(f"FAIL: JS syntax error in script #{i+1}:\n{msg}", file=sys.stderr)
            sys.exit(1)
    finally:
        os.unlink(fname)
PY
fi

echo "ok retro-riot/index.html"
