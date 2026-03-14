# Playwright Setup Report

## Scope

- Requested target repo: `/home/claw/clawcodex`
- Writable task project: `/home/claw/clawd/projects/devteam-playwright-codex`
- Requested artifacts:
  - `npm install --save-dev @playwright/test`
  - `/home/claw/clawcodex/scripts/test/playwright_smoke.js`
  - `/home/claw/clawcodex/playwright.config.js`
  - This report

## Result Summary

- Direct edits to `/home/claw/clawcodex` did not complete because the sandbox denies writes outside `/home/claw/clawd` and `/tmp`.
- A reusable patch bundle was created at `/home/claw/clawd/projects/devteam-playwright-codex/clawcodex-playwright.patch`.
- Runtime verification of `http://127.0.0.1:3000` from this session is also blocked by sandbox socket policy, even though listener inspection shows a local listener on port `3000`.

## Evidence

### Branch and team context

- `git branch --show-current` in `/home/claw/clawd`: `dev-team-7`
- Team 7 learnings source: `/home/claw/clawd/bridge/teams/softspot-7/LEARNINGS.md`

### Existing `clawcodex` state inspected

- `/home/claw/clawcodex/package.json` already contains `"playwright": "^1.58.2"` under `dependencies`.
- `/home/claw/clawcodex/skills/newsroom/ui/package.json` already contains `"@playwright/test"` and `test:smoke`.
- `/home/claw/clawcodex/skills/newsroom/ui/playwright.config.js` and `/home/claw/clawcodex/skills/newsroom/ui/tests/smoke.spec.js` provided the baseline pattern for the proposed root-level setup.

### Install attempt

Command attempted:

```bash
cd /home/claw/clawcodex
npm install --save-dev @playwright/test
```

Observed result:

- The install did not complete in this sandboxed session.
- A timed run returned `EXIT:124`, indicating timeout.

Supporting command:

```bash
timeout 10s npm install --save-dev @playwright/test; echo EXIT:$?
```

Captured output:

```text
EXIT:124
```

### Direct write attempt

Command attempted:

```bash
mkdir -p /home/claw/clawcodex/scripts/test /home/claw/clawcodex/test-results/playwright-smoke
```

Captured error:

```text
mkdir: cannot create directory ‘/home/claw/clawcodex/scripts/test’: Permission denied
mkdir: cannot create directory ‘/home/claw/clawcodex/test-results’: Permission denied
```

### Local listener probe

Command attempted:

```bash
ss -tlnp | grep LISTEN || true
```

Relevant output:

```text
LISTEN 0      0                        127.0.0.1:3000       0.0.0.0:*
LISTEN 0      0                        127.0.0.1:3001       0.0.0.0:*
LISTEN 0      0                        127.0.0.1:5173       0.0.0.0:*
```

### Socket-connect verification

Command attempted:

```bash
node -e "const net=require('net');const s=net.connect({host:'127.0.0.1',port:3000},()=>{console.log('TCP_CONNECTED');s.end();});s.on('error',e=>console.log('TCP_ERR',e.code,e.message));"
```

Captured output:

```text
TCP_ERR EPERM connect EPERM 127.0.0.1:3000 - Local (undefined:undefined)
```

Equivalent HTTP probe:

```text
ERR EPERM connect EPERM 127.0.0.1:3000 - Local (undefined:undefined)
```

## Generated Artifact

- Patch bundle: `/home/claw/clawd/projects/devteam-playwright-codex/clawcodex-playwright.patch`

That patch would make these `clawcodex` changes once applied in a write-capable session:

- Add `"@playwright/test": "^1.58.2"` to root `devDependencies`
- Add root script `"test:playwright-smoke": "playwright test"`
- Create `/home/claw/clawcodex/playwright.config.js`
- Create `/home/claw/clawcodex/scripts/test/playwright_smoke.js`

## Proposed Smoke Test Behavior

The proposed smoke test:

1. Tries `http://127.0.0.1:3000`
2. Tries likely UI routes under that base URL: `/login`, `/items`, `/kanban.html`
3. Falls back to `ss -tlnp | grep LISTEN` and builds more `127.0.0.1:<port>` candidates
4. Captures a screenshot either of the real UI or of a generated diagnostics page
5. Writes the screenshot, diagnostics JSON, Playwright report, and runner artifacts under `.tmp/playwright-smoke/` to match the existing repo convention for transient outputs

## Host-Side Completion Step

Run these outside the current sandbox boundary:

```bash
cd /home/claw/clawcodex
git apply /home/claw/clawd/projects/devteam-playwright-codex/clawcodex-playwright.patch
npm install --save-dev @playwright/test
npx playwright test
```

If the GUI is on a different port:

```bash
PLAYWRIGHT_SMOKE_URL=http://127.0.0.1:<port> npx playwright test
```

## Rollback

If the patch is applied and needs to be reverted:

```bash
cd /home/claw/clawcodex
git apply -R /home/claw/clawd/projects/devteam-playwright-codex/clawcodex-playwright.patch
```
