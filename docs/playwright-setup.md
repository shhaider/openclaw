# Playwright GUI Testing — Quick-Start for Codex Workers

## Overview

Playwright is configured to run browser-based GUI tests against the Scribblios
web UI (`http://localhost:3001`). Tests run in headless Chromium only.

## Prerequisites

| Requirement | Notes |
|---|---|
| Scribblios running on port 3001 | Start it before running tests |
| Node.js ≥ 18 | Already on this host |
| `@playwright/test` installed | Checked in via `package.json` devDependencies |
| Chromium browser binary | Install once with `npx playwright install chromium` |

### One-time browser install

```bash
npx playwright install chromium
```

---

## Running Tests

### Full suite

```bash
./scripts/gui/run_gui_tests.sh
```

### Filter by name

```bash
./scripts/gui/run_gui_tests.sh --grep "smoke"
```

### Run a specific file

```bash
npx playwright test tests/gui/smoke.spec.js
```

### Headed mode (useful for local debugging)

```bash
npx playwright test --headed
```

### Debug mode (step through interactively)

```bash
npx playwright test --debug
```

---

## Config (`playwright.config.js`)

| Setting | Value |
|---|---|
| `baseURL` | `http://localhost:3001` |
| `testDir` | `./tests/gui` |
| `outputDir` | `.sandbox/playwright-results` |
| `timeout` | 30 000 ms per test |
| `retries` | 1 (auto-retry on failure) |
| Browser | Chromium (headless) |

---

## Writing a New Test

Create a new file under `tests/gui/`. File name must end in `.spec.js`.

```js
const { test, expect } = require('@playwright/test');

test('my feature works', async ({ page }) => {
  await page.goto('/my-route');                          // relative to baseURL
  await expect(page.locator('h1')).toBeVisible();
  await page.screenshot({ path: '.sandbox/playwright-results/my-feature.png' });
});
```

### Common patterns

```js
// Click a button
await page.click('text=Submit');

// Fill a form field
await page.fill('input[name="title"]', 'Hello World');

// Wait for navigation
await page.waitForURL('**/dashboard');

// Assert text visible
await expect(page.locator('.result')).toContainText('Success');

// Screenshot
await page.screenshot({ path: '.sandbox/playwright-results/step.png', fullPage: true });
```

---

## Results & Artefacts

- **JSON report:** `.sandbox/playwright-results/report.json`
- **Screenshots** (on failure): `.sandbox/playwright-results/`
- **Console:** list reporter output to stdout during the run

---

## Smoke Test (`tests/gui/smoke.spec.js`)

The included smoke test:
1. Navigates to `/`
2. Asserts the page title is non-empty
3. Saves a full-page screenshot to `.sandbox/playwright-results/smoke-homepage.png`

Run it with:
```bash
npx playwright test tests/gui/smoke.spec.js
```

---

## Troubleshooting

| Symptom | Fix |
|---|---|
| `browserType.launch: Executable doesn't exist` | Run `npx playwright install chromium` |
| `Connection refused` on port 3001 | Start Scribblios first |
| Tests time out | Increase `timeout` in `playwright.config.js` or check app health |
| Screenshot blank/white | App may not have finished rendering; add `await page.waitForLoadState('networkidle')` |
