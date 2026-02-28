# Multi-Repo Docs Template

A ready-to-use [MkDocs Material](https://squidfun.github.io/mkdocs-material/) template that aggregates documentation from multiple sibling repositories into a single searchable site.

## Quick Start

### With Claude Code (recommended)

```bash
git clone <this-repo> my-docs
cd my-docs && rm -rf .git && git init
# Open in Claude Code — CLAUDE.md guides you through setup interactively
```

Claude Code will discover your repos, ask what to include, and configure everything.

### Manual Setup

```bash
git clone <this-repo> my-docs
cd my-docs && rm -rf .git && git init
```

**Three files to configure:**

1. **`docs.conf`** — map your repos and files
2. **`mkdocs.yml`** — set site name, URL, and nav sections
3. **`docs/index.md`** — customize landing page cards

Then run:

```bash
bash scripts/setup.sh    # creates venv, installs deps, runs first build
mkdocs serve             # preview at http://localhost:8000
```

## How It Works

Your repos live as siblings in a parent directory:

```
parent/
├── my-docs/              ← this repo
├── example-api/          ← source repo
├── example-frontend/     ← source repo
└── example-infra/        ← source repo
```

`build-docs.sh` reads `docs.conf` and copies markdown files from sibling repos into `docs/` subdirectories. MkDocs then builds them into a static site.

**Source of truth stays in each repo** — this repo only aggregates for search and navigation.

## Configuration

### `docs.conf`

Pipe-delimited file mapping source files to documentation sections:

```
# SECTION_DIR | SOURCE_REPO | SOURCE_FILE | DEST_FILE
api      | example-api      | README.md               | index.md
api      | example-api      | docs/authentication.md  | authentication.md
frontend | example-frontend | README.md               | index.md
```

| Column | Description |
|--------|-------------|
| `SECTION_DIR` | Folder name under `docs/` (auto-created by build script) |
| `SOURCE_REPO` | Sibling repo directory name |
| `SOURCE_FILE` | Path within the source repo |
| `DEST_FILE` | Filename under `docs/SECTION_DIR/` |

### `mkdocs.yml`

Search for `CHANGEME` to find the values you need to update:

- `site_name` — your site's title
- `site_description` — brief description
- `site_url` — production URL (or `http://localhost:8000` for local-only)
- `nav` — must match your `docs.conf` sections

### `docs/index.md`

Landing page with Material grid cards. Replace the example cards with your own sections.

## Adding a New Section

1. **Add lines to `docs.conf`** for the new repo's files
2. **Add a nav entry** in `mkdocs.yml` under the `nav:` key
3. **Add a card** to `docs/index.md` (optional but recommended)
4. **Add the section dir** to `.gitignore` (e.g., `docs/newsection/`)
5. **Rebuild:** `bash scripts/build-docs.sh && mkdocs build --clean`

## Theme

This template includes the **Evergarden** theme — a forest green/neutral palette with purple accents, supporting both light and dark modes. It's referenced in `mkdocs.yml` under `extra_css`.

To use default Material colors instead, comment out or remove the `extra_css` line:

```yaml
# extra_css:
#   - stylesheets/evergarden.css
```

## Deployment

### Local Preview

```bash
source .venv/bin/activate
mkdocs serve
```

### GitHub Pages

```bash
source .venv/bin/activate
bash scripts/build-docs.sh
mkdocs gh-deploy --clean
```

### Self-Hosted Server (SCP)

```bash
export DOCS_DEPLOY_HOST=user@myserver
export DOCS_DEPLOY_DIR=/var/www/docs/site    # optional, this is the default
bash scripts/deploy.sh
```

### Static Hosting (Netlify / Vercel)

Build command: `bash scripts/build-docs.sh && mkdocs build --clean`
Publish directory: `site/`

## Scripts

| Script | Purpose |
|--------|---------|
| `scripts/setup.sh` | One-time: create venv, install deps, run first build |
| `scripts/build-docs.sh` | Copy files from sibling repos per `docs.conf` |
| `scripts/deploy.sh` | Build and SCP deploy (requires `DOCS_DEPLOY_HOST` env var) |

## Requirements

- Python 3.8+
- Git
- Sibling repos cloned in the same parent directory
