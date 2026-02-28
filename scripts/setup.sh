#!/usr/bin/env bash
set -euo pipefail

# setup.sh — One-time setup: create venv, install dependencies, run first build
# Run from the repo root: bash scripts/setup.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

cd "$REPO_ROOT"

echo "=== Step 1: Create Python virtual environment ==="
if [[ -d .venv ]]; then
    echo "Virtual environment already exists at .venv/"
else
    python3 -m venv .venv
    echo "Created .venv/"
fi

echo ""
echo "=== Step 2: Install dependencies ==="
source .venv/bin/activate 2>/dev/null || source .venv/Scripts/activate 2>/dev/null
pip install -q -r requirements.txt
echo "Dependencies installed."

echo ""
echo "=== Step 3: Build docs from sibling repos ==="
bash scripts/build-docs.sh

echo ""
echo "=== Step 4: Build static site ==="
mkdocs build --clean
echo "Site built in site/"

echo ""
echo "=== Done! ==="
echo "Preview your site:  source .venv/bin/activate && mkdocs serve"
echo "Then open:          http://localhost:8000"
