// playwright.config.js — Playwright GUI testing config for Codex worker agents
// Target: Scribblios web UI (http://localhost:3001)
// @ts-check
const { defineConfig, devices } = require('@playwright/test');

module.exports = defineConfig({
  testDir: './tests/gui',
  outputDir: '.sandbox/playwright-results',
  timeout: 30000,
  retries: 1,
  reporter: [['list'], ['json', { outputFile: '.sandbox/playwright-results/report.json' }]],

  use: {
    baseURL: 'http://localhost:3001',
    headless: true,
    screenshot: 'only-on-failure',
    video: 'off',
  },

  projects: [
    {
      name: 'chromium',
      use: { ...devices['Desktop Chrome'] },
    },
  ],
});
