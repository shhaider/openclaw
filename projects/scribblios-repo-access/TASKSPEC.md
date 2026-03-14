# TASKSPEC: Scribblios Private Repo & Server File Access Connector

**Status:** Design / Pre-implementation  
**Date:** 2026-03-13  
**Objective:** Enable the Scribblios research agent to read private local repos and server files as source material when generating content.

---

## Background & Current State

Scribblios (clawcodex newsroom engine) currently fetches sources from:
- HTTP URLs (web fetch)
- Pre-ingested KG data (Wikipedia, Wikiquote, Wikidata)
- RSS feeds, PubMed, OpenAlex, SemanticScholar, CrossRef
- Anna's Archive connector (books/papers)

**Key finding:** A `local_archives` connector **already exists** in `skills/newsroom/lib/ingestion.js`. It reads file paths from `newsroom.config.json → local_archives.paths[]`, traverses directories, and inserts rows as `source_type: 'local_archive'`. The foundation is built.

**Gaps preventing use for "read our codebase and spec it":**
1. Paths are global config only — no per-job override
2. No secret/credential filtering (`.env`, `*.key`, etc.)
3. No gitignore awareness
4. No git metadata (branch, commit hash, last-modified)
5. No external GitHub/GitLab token-based access
6. No UI affordance for specifying paths when creating a job

---

## Design Options

### Option 1: Local File Connector (extend existing `local_archives`)

**What it does:** At job-creation time, the user provides a list of local paths/directories. The research agent reads them inline during the ingestion phase using the existing `collectArchiveFiles` → `readTextSafe` path, and includes their content as source material. No separate KG indexing needed.

**Implementation complexity: LOW** — the pipeline already exists. Required changes:

| File | Change |
|------|--------|
| `lib/ingestion.js` | Accept per-job `local_archives` override in `ingestSources({ ..., localArchivesOverride })` that merges/overrides global config |
| `lib/util.js` | Add `filterSecretFiles(paths)` — skip `.env`, `*.key`, `*.pem`, `id_rsa`, `credentials*`, `secrets*`, `.git/config` |
| `scripts/newsroom_new.js` | Accept `--local-paths "/path/a,/path/b"` CLI flag, persist to job input JSON |
| `config/newsroom.config.json` | Document `local_archives` schema; add `secret_filter_patterns[]` |
| (optional) UI job-creation form | Text field for local paths |

**How user specifies paths:**
```bash
# CLI
node skills/newsroom/scripts/newsroom_new.js "Spec improvements to the clawcodex ingestion pipeline" \
  --local-paths "/home/claw/clawcodex,/home/claw/clawd/projects/wkg-phase1"

# Config (global default)
{ "local_archives": { "enabled": true, "paths": ["/home/claw/clawcodex"] } }
```

**Privacy considerations:**
- Must filter: `.env*`, `*.pem`, `*.key`, `id_rsa*`, `*credentials*`, `*secret*`, `*token*`, `.git/config`, `node_modules/`
- Recommend allowlist of extensions: `.md`, `.txt`, `.js`, `.ts`, `.json` (non-schema), `.yaml`
- Recommend a `max_chars_per_file` cap (already exists at 15,000) to prevent huge file dumps
- Log which files were included/excluded for audit trail

**Best for:** "I want Scribblios to read our codebase and spec how to improve it" ✅  
This is the primary use case — point at a directory, get inline context, write the spec. Simple, immediate.

---

### Option 2: Git Repo Ingestion (KG namespace)

**What it does:** Run a one-time (or scheduled) ingest of a git repo's text/markdown files into the KG database under a custom namespace (e.g., `local:clawcodex`). Files become permanently searchable via existing KG queries — same as Wikipedia but from your repo.

**Implementation complexity: MEDIUM-HIGH**

| File | Change |
|------|--------|
| New: `connectors/git-repo/lib/index.js` | Git repo walker — uses `simple-git` or shell `git ls-files` to enumerate tracked files, respects `.gitignore` |
| New: `connectors/git-repo/scripts/git_repo_ingest.js` | CLI: `--repo-path --namespace --branch --exts` |
| New: `connectors/git-repo/lib/github_client.js` | GitHub API v3 — token auth, tree listing, blob fetch for external repos |
| `wikimedia_kg/` or new KG DB | Either reuse KG schema with a new `source` field, or create a `local_kg` DB with FTS |
| Query layer | Add `local:` namespace routing in KG query scripts |

**How user specifies repos:**
```bash
# Local repo
node skills/newsroom/connectors/git-repo/scripts/git_repo_ingest.js \
  --repo-path /home/claw/clawcodex \
  --namespace local:clawcodex \
  --exts .md,.js,.ts,.txt

# External via GitHub token (env var)
GITHUB_TOKEN=ghp_xxx node skills/newsroom/connectors/git-repo/scripts/git_repo_ingest.js \
  --github-repo myorg/private-repo \
  --namespace github:myorg/private-repo
```

**Privacy considerations:**
- Uses `git ls-files` — only tracked, committed files. Ignores untracked secrets (good).
- Still need to filter `.env*`, credential files that were accidentally committed
- External GitHub tokens must be stored encrypted (Phase D tenant-secrets mechanism)
- KG DB becomes a persistent copy — deleting from source doesn't delete from KG

**Best for:** Permanent, searchable reference that multiple jobs can query. Good for: "always have our architecture docs available."  
**Not best for:** One-off "read this repo and write a spec today."

---

### Option 3: Hybrid (Recommended Architecture)

**What it does:** Combine both:
- **Local connector** (Option 1) for per-job, ad-hoc context injection — zero ingestion overhead
- **KG ingestion** (Option 2) for permanent, searchable reference material (architecture docs, stable specs)

**Implementation complexity: MEDIUM** — build Option 1 first (days), then Option 2 (weeks).

**How user specifies sources:**
```bash
# Per-job inline context (Option 1 path)
node newsroom_new.js "topic" --local-paths "/home/claw/clawcodex"

# Permanent KG reference (Option 2 path, run once)
node git_repo_ingest.js --repo-path /home/claw/clawcodex --namespace local:clawcodex
# Then jobs automatically query local:clawcodex KG namespace
```

---

## Comparison Table

| Criterion | Option 1: Local Connector | Option 2: KG Ingestion | Option 3: Hybrid |
|-----------|--------------------------|----------------------|-----------------|
| Implementation effort | ~1 day | ~1-2 weeks | 1 day + 1-2 weeks |
| Per-job flexibility | ✅ Any path at job time | ❌ Must pre-ingest | ✅ Both |
| Searchability | ❌ Full text, not searchable | ✅ FTS indexed | ✅ Both |
| Secret risk | Medium (filter needed) | Low (git-tracked only) | Medium initially |
| Staleness | None (reads live) | Present (re-ingest needed) | None for Option 1 path |
| External GitHub support | ❌ Not needed | ✅ Via token | ✅ Via Option 2 |
| "Read codebase → write spec" | ✅ Perfect fit | ⚠️ Overkill | ✅ Start with Option 1 |
| Already partially built | ✅ Yes | ❌ No | ✅ Build on existing |

---

## Recommendation

**Build Option 1 first. It's mostly already there.**

The `local_archives` connector in `ingestion.js` is already reading local files and inserting them as sources. The work required is:

1. **Per-job path override** — pass `localArchivesOverride` to `ingestSources()` so job JSON can specify paths instead of relying on global config. (~50 lines of code)

2. **Secret filtering** — add a `filterSecretFiles()` utility that drops files matching dangerous patterns before reading. (~30 lines)

3. **CLI flag** — add `--local-paths` to `newsroom_new.js` that persists to the job's input JSON. (~20 lines)

Total: ~100 lines of code, 1 day of work, immediately useful.

**For "I want Scribblios to read our codebase and spec how to improve it":**
- Option 1 is the answer. Point `--local-paths` at `/home/claw/clawcodex`, run the job, the research agent gets all `.md`/`.js`/`.ts` files as inline source material, writes the spec.
- No KG needed. No indexing delay. Live file reads.

**Add Option 2 (KG ingestion) later** if the use case evolves to: "always have our architecture searchable across all jobs" or "external GitHub private repos."

---

## Acceptance Criteria

- [ ] `ingestSources()` accepts per-job `localArchivesOverride: { enabled, paths, include_exts, max_files_total }`
- [ ] Secret filter drops: `.env*`, `*.key`, `*.pem`, `id_rsa*`, `*credential*`, `*secret*`, `node_modules/`, `.git/`
- [ ] `newsroom_new.js --local-paths` flag persists paths to job input JSON
- [ ] Ingestion manifest artifact records exactly which files were included/excluded
- [ ] Integration test: create job with `--local-paths /home/claw/clawcodex/README.md`, verify source row appears with `source_type: local_archive` and correct content hash
- [ ] No secrets appear in `raw_text_path` artifacts (test with a decoy `.env` in test fixture)

---

## Out of Scope (this spec)

- External GitHub/GitLab token connector (Option 2 future work)
- KG namespace ingestion of git repos (Option 2 future work)
- UI form changes for path selection (can follow after CLI works)
- Git metadata (branch, commit hash) in source rows (nice-to-have, post-MVP)
