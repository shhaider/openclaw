# PLAN: Scribblios Repo Access Connector

**Approach:** Option 1 (Local File Connector) — extend the existing `local_archives` mechanism  
**Estimated effort:** ~1 day  
**Complexity:** Low (existing pipeline, surgical additions)

---

## Phase 1: Core (MVP — ~1 day)

### Step 1: Secret filter utility
**File:** `skills/newsroom/lib/secret_filter.js` (new)

```js
const SECRET_PATTERNS = [
  /\.env(\..+)?$/i,
  /\.key$/i, /\.pem$/i, /\.p12$/i, /\.pfx$/i,
  /id_rsa/i, /id_ed25519/i,
  /credential/i, /secret/i,
  /\.npmrc$/, /\.netrc$/,
  /auth\.json$/i,
  /service.account.*\.json$/i,
];
const SECRET_DIRS = ['node_modules', '.git', '.ssh', '.gnupg'];

function isSafeFile(filePath) {
  const parts = filePath.split('/');
  if (parts.some(p => SECRET_DIRS.includes(p))) return false;
  const base = parts[parts.length - 1];
  return !SECRET_PATTERNS.some(rx => rx.test(base));
}

module.exports = { isSafeFile };
```

### Step 2: Per-job override in `ingestSources()`
**File:** `skills/newsroom/lib/ingestion.js`

Change signature:
```js
async function ingestSources({ db, contentId, dryRun, force, fetchImpl, localArchivesOverride })
```

Merge logic (before `archiveCfg` is used):
```js
const archiveCfg = {
  ...config.local_archives,
  ...(localArchivesOverride || {})
};
```

Apply `isSafeFile` filter in `collectArchiveFiles` loop:
```js
const { isSafeFile } = require('./secret_filter');
// ...
if (!isSafeFile(full)) continue; // skip secrets
```

Add exclusion log to the manifest artifact:
```js
data: { total_files_selected, total_files_skipped_secret, roots, sampled_files }
```

### Step 3: Load per-job paths from input JSON
**File:** `skills/newsroom/scripts/newsroom_run.js` (or wherever `ingestSources` is called)

Read `inputBlock.local_archives` if present and pass as `localArchivesOverride`.

### Step 4: CLI flag in job creation
**File:** `skills/newsroom/scripts/newsroom_new.js`

Add `--local-paths <comma-separated-paths>` flag. Persist to job input JSON:
```json
{
  "local_archives": {
    "enabled": true,
    "paths": ["/home/claw/clawcodex"],
    "include_exts": [".md", ".js", ".ts", ".txt", ".yaml"]
  }
}
```

---

## Phase 2: Validation & Tests (~half day)

- Unit test `isSafeFile()` — fixture with `.env`, `id_rsa`, `README.md` — verify correct allow/deny
- Integration test: create job with `--local-paths` pointing at a test dir containing both safe files and a decoy `.env`, verify:
  - Safe files appear as `source_type: local_archive` rows
  - Decoy `.env` does not appear
  - Manifest artifact records `total_files_skipped_secret: 1`
- Manual smoke: `newsroom_new.js "Scribblios ingestion improvements" --local-paths /home/claw/clawcodex`

---

## Phase 3: Optional Enhancements (future)

| Enhancement | Effort | Value |
|-------------|--------|-------|
| `.gitignore` awareness | 1 day | Medium — avoids build artifacts |
| Git metadata in source rows (branch, commit, mtime) | 0.5 day | Low — nice provenance |
| UI path selector in job-creation form | 1 day | Medium — better UX |
| External GitHub/GitLab token connector | 3–5 days | High for external repos |
| KG namespace ingestion (git repo → FTS index) | 1–2 weeks | High for persistent search |

---

## File Change Summary

| File | Type | Lines |
|------|------|-------|
| `skills/newsroom/lib/secret_filter.js` | New | ~30 |
| `skills/newsroom/lib/ingestion.js` | Edit | ~20 |
| `skills/newsroom/scripts/newsroom_new.js` | Edit | ~20 |
| `skills/newsroom/scripts/newsroom_run.js` | Edit | ~10 |
| Tests | New | ~60 |

**Total: ~140 lines**

---

## Usage After Implementation

```bash
# One-off: read clawcodex codebase and write an improvement spec
node skills/newsroom/scripts/newsroom_new.js \
  "Write a detailed implementation spec for improving the Scribblios ingestion pipeline" \
  --local-paths "/home/claw/clawcodex,/home/claw/clawd/projects/wkg-phase1"

node skills/newsroom/scripts/newsroom_run.js <content_id>

# Check what files were included
cat skills/newsroom/runs/<content_id>/sources/local_archive_manifest*.json | jq '.sampled_files'
```

---

## Risks & Mitigations

| Risk | Mitigation |
|------|-----------|
| Secrets accidentally included | `isSafeFile()` filter + manifest audit log |
| Huge files blowing context | `max_chars_per_file: 15000` already caps per-file (configurable) |
| Too many files slowing ingestion | `max_files_total: 250` default cap |
| Path traversal to sensitive dirs | Allowlist extensions + secret dir filter |
| Per-job paths not persisted | Persist to job input JSON, validated at ingest time |
