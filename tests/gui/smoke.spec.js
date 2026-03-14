// smoke.spec.js — Scribblios GUI smoke test for Codex worker agents
// Verifies the app loads, has a non-empty title, and captures a screenshot.
const { test, expect } = require('@playwright/test');

test.describe('Scribblios smoke', () => {
  test('homepage loads with a non-empty title', async ({ page }) => {
    await page.goto('/');

    const title = await page.title();
    expect(title).toBeTruthy();
    expect(title.length).toBeGreaterThan(0);

    // Capture baseline screenshot for visual reference
    await page.screenshot({
      path: '.sandbox/playwright-results/smoke-homepage.png',
      fullPage: true,
    });
  });
});
