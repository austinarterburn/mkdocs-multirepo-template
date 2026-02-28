#!/usr/bin/env bash
set -euo pipefail

# build-docs.sh — Copy docs from sibling repos into docs/ for MkDocs build
# Reads mappings from docs.conf. Run from the repo root: bash scripts/build-docs.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
PARENT="$(cd "$REPO_ROOT/.." && pwd)"
DOCS="$REPO_ROOT/docs"
CONF="$REPO_ROOT/docs.conf"

if [[ ! -f "$CONF" ]]; then
    echo "ERROR: docs.conf not found at $CONF"
    exit 1
fi

# --- Helper: check if value is in a space-delimited list ---
contains() {
    local list="$1" item="$2"
    [[ " $list " == *" $item "* ]]
}

# --- Parse docs.conf to discover unique sections and repos ---
SECTIONS=""
REPOS=""
while IFS='|' read -r section repo src dst; do
    section="${section//$'\r'/}"
    [[ "$section" =~ ^[[:space:]]*# ]] && continue
    [[ -z "${section// /}" ]] && continue

    section="$(echo "$section" | xargs)"
    repo="$(echo "$repo" | xargs)"

    contains "$SECTIONS" "$section" || SECTIONS="$SECTIONS $section"
    contains "$REPOS" "$repo" || REPOS="$REPOS $repo"
done < "$CONF"

# Trim leading space
SECTIONS="${SECTIONS# }"
REPOS="${REPOS# }"

# --- Verify sibling repos exist ---
MISSING=""
for repo in $REPOS; do
    if [[ ! -d "$PARENT/$repo" ]]; then
        MISSING="$MISSING $repo"
    fi
done

if [[ -n "$MISSING" ]]; then
    echo "ERROR: Missing sibling repos:$MISSING"
    echo "Expected at: $PARENT/"
    echo ""
    echo "Make sure these repos are cloned as siblings of this repo."
    exit 1
fi

# --- Clean copied section dirs ---
for section in $SECTIONS; do
    rm -rf "$DOCS/$section"
done

# --- Copy files per docs.conf ---
COUNT=0
ERRORS=0
while IFS='|' read -r section repo src dst; do
    section="${section//$'\r'/}"
    [[ "$section" =~ ^[[:space:]]*# ]] && continue
    [[ -z "${section// /}" ]] && continue

    section="$(echo "$section" | xargs)"
    repo="$(echo "$repo" | xargs)"
    src="$(echo "$src" | xargs)"
    dst="$(echo "$dst" | xargs)"

    src_path="$PARENT/$repo/$src"
    dst_path="$DOCS/$section/$dst"

    if [[ ! -f "$src_path" ]]; then
        echo "WARN: Source file not found: $src_path (from docs.conf: $repo/$src)"
        ERRORS=$((ERRORS + 1))
        continue
    fi

    mkdir -p "$(dirname "$dst_path")"
    cp "$src_path" "$dst_path"
    COUNT=$((COUNT + 1))
done < "$CONF"

# --- Fix relative links in index.md files ---
# READMEs often reference docs/ subfolder: [link](docs/foo.md) → [link](foo.md)
for section in $SECTIONS; do
    idx_file="$DOCS/$section/index.md"
    if [[ -f "$idx_file" ]]; then
        sed -i.bak 's|(docs/|(|g' "$idx_file" && rm -f "$idx_file.bak"
    fi
done

# --- Count unique items ---
REPO_COUNT=0
for _ in $REPOS; do REPO_COUNT=$((REPO_COUNT + 1)); done
SECTION_COUNT=0
for _ in $SECTIONS; do SECTION_COUNT=$((SECTION_COUNT + 1)); done

# --- Summary ---
echo "build-docs: $COUNT files copied from $REPO_COUNT repos into $SECTION_COUNT sections"
if [[ $ERRORS -gt 0 ]]; then
    echo "build-docs: $ERRORS warnings (missing source files)"
fi
