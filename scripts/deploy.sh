#!/usr/bin/env bash
set -euo pipefail

# deploy.sh — Build docs and deploy to a remote server via SCP
# Run from the repo root: bash scripts/deploy.sh
#
# Configuration via environment variables:
#   DOCS_DEPLOY_HOST  — required — user@host (e.g., azureuser@10.0.0.1)
#   DOCS_DEPLOY_DIR   — optional — remote directory (default: /var/www/docs/site)
#
# Example:
#   DOCS_DEPLOY_HOST=azureuser@myserver DOCS_DEPLOY_DIR=/var/www/html bash scripts/deploy.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

DEPLOY_HOST="${DOCS_DEPLOY_HOST:?Set DOCS_DEPLOY_HOST (e.g., user@server)}"
DEPLOY_DIR="${DOCS_DEPLOY_DIR:-/var/www/docs/site}"

cd "$REPO_ROOT"

echo "=== Step 1: Copy docs from sibling repos ==="
bash scripts/build-docs.sh

echo ""
echo "=== Step 2: Build static site ==="
source .venv/bin/activate 2>/dev/null || source .venv/Scripts/activate 2>/dev/null
mkdocs build --clean
echo "Site built in site/"

echo ""
echo "=== Step 3: Deploy to $DEPLOY_HOST:$DEPLOY_DIR ==="
scp -r site/ "$DEPLOY_HOST:$DEPLOY_DIR/../"
echo "Deploy complete!"
echo ""
echo "Files uploaded to $DEPLOY_HOST:$DEPLOY_DIR"
