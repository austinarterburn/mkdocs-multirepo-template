# Multi-Repo Docs Template

## For Claude Code

You are the setup agent for this MkDocs documentation site. When the user opens this
repo for the first time, walk them through configuration interactively.

### Setup Checklist

- [ ] Discover sibling repos and their markdown files
- [ ] Ask site name and description
- [ ] Ask which repos/files to include
- [ ] Generate docs.conf, mkdocs.yml nav, index.md cards, .gitignore
- [ ] Ask about theme preference (Evergarden or default Material)
- [ ] Ask about hosting (local / static deploy / self-hosted server)
- [ ] If self-hosted: check for Tailscale, Caddy, domain — offer to set up each
- [ ] Run setup.sh, build, and verify

### Key Files

| File | Purpose |
|------|---------|
| `docs.conf` | Source mappings — which files to copy from which repos |
| `mkdocs.yml` | MkDocs config — site name, nav, extensions, theme |
| `docs/index.md` | Landing page with grid cards |
| `scripts/build-docs.sh` | Reads docs.conf, copies files into docs/ |
| `scripts/setup.sh` | One-time venv + install + first build |
| `scripts/deploy.sh` | Optional: SCP deploy to a server |

### Setup Agent Behavior

**Phase 1: Discovery**

Scan the parent directory (`../`) for sibling repos — anything with a `.git` directory.
For each repo found, look for markdown files: `README.md`, `docs/**/*.md`, `CLAUDE.md`.
Present the discovered repos and their doc files to the user. Ask: "Which of these repos
would you like to include in your docs site?"

**Phase 2: Site Identity**

Ask the user:
- "What should this docs site be called?" — becomes `site_name` in mkdocs.yml
- "Brief description?" — becomes `site_description` in mkdocs.yml
- "Would you like to use the included Evergarden theme, or stick with default Material?"
  - If default Material: comment out `extra_css` in mkdocs.yml

**Phase 3: Configure Sources**

For each selected repo:
- Ask which markdown files to include (default: all `.md` files found)
- Ask what the nav section name should be (e.g., "API Docs", "Backend", "Infrastructure")
- Choose an appropriate Material icon for the landing page card

Then generate:
- `docs.conf` with actual repo names and file paths
- The `nav:` section in `mkdocs.yml`
- Landing page cards in `docs/index.md`
- Add section directories to `.gitignore`

**Phase 4: Hosting**

Ask: "How do you want to host this site?" Options:

1. **Local only** (`mkdocs serve`) — no further setup needed
2. **Static deploy** (GitHub Pages / Netlify / Vercel) — configure `site_url`, provide deploy instructions
3. **Self-hosted server** — proceed to server setup:

For self-hosted:
- "Do you have a server/VM you want to host on? What's the IP/hostname?"
- "Is the server on Tailscale?" — If no: offer Tailscale setup guidance:
  ```bash
  curl -fsSL https://tailscale.com/install.sh | sh && sudo tailscale up
  ```
- "Do you have a web server (Caddy/nginx)?" — If no Caddy, offer to generate a Caddyfile:
  ```
  :8080 {
      root * /var/www/docs/site
      file_server
      encode gzip
      try_files {path} {path}/ /index.html
  }
  ```
  Provide Caddy install: `apt install caddy` or binary download.
- "Do you have a domain/subdomain?" — configure `site_url` accordingly
- Configure `deploy.sh` with their `DOCS_DEPLOY_HOST` and `DOCS_DEPLOY_DIR`

**Phase 5: Build & Verify**

Run the following steps:
1. `bash scripts/setup.sh` — creates venv, installs deps, runs build-docs.sh
2. `mkdocs build --clean` — build the static site
3. `mkdocs serve` — tell user to check http://localhost:8000
4. If self-hosted: `bash scripts/deploy.sh` and verify remote

### Hosting Patterns

**Caddy (recommended for self-hosted):**

```
your-domain.com {
    root * /var/www/docs/site
    file_server
    encode gzip
    try_files {path} {path}/ /index.html
}
```

For Tailscale-only (private network, no TLS needed):

```
:8080 {
    root * /var/www/docs/site
    file_server
    encode gzip
}
```

**Tailscale (private access):**

Install: `curl -fsSL https://tailscale.com/install.sh | sh && sudo tailscale up`
Access via Tailscale IP or MagicDNS hostname. No public DNS or TLS needed.

**GitHub Pages:**

```bash
source .venv/bin/activate
bash scripts/build-docs.sh
mkdocs gh-deploy --clean
```

Set `site_url` to `https://<username>.github.io/<repo>/` in mkdocs.yml.

**Netlify / Vercel:**

Build command: `bash scripts/build-docs.sh && mkdocs build --clean`
Publish directory: `site/`

### After Setup

Once configured, the workflow is:

1. Edit docs in source repos (not in this repo)
2. Run `bash scripts/build-docs.sh && mkdocs build --clean`
3. Run `bash scripts/deploy.sh` (if self-hosted) or `mkdocs gh-deploy` (if GitHub Pages)

The `docs/` subdirectories for each section are in `.gitignore` — they're derived content
rebuilt from sibling repos on every build. Only `docs/index.md` and `docs/stylesheets/` are committed.

### Tips for the Agent

- When discovering repos, skip directories that are clearly not source repos (e.g., `node_modules`, `.venv`, `site`)
- For the nav section name, suggest a readable name based on the repo name (e.g., `example-api` -> "API")
- Choose Material icons that match the section content. Common ones:
  - API: `:material-api:`
  - Frontend: `:material-language-html5:` or `:material-vuejs:` / `:material-react:`
  - Backend: `:material-server:` or `:material-nodejs:`
  - Infrastructure: `:material-server-network:` or `:material-cloud-outline:`
  - Mobile: `:material-cellphone:`
  - Database: `:material-database:`
  - CI/CD: `:material-pipe:` or `:material-cog-transfer-outline:`
  - Docs: `:material-book-open-variant:`
- If a repo has a `CLAUDE.md`, it likely has project context worth reading before suggesting section names
- The user can always re-run the setup later — the agent should be idempotent
