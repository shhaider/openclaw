#!/usr/bin/env bash
# run_gui_tests.sh — Run Playwright GUI tests for Scribblios
# Usage: ./scripts/gui/run_gui_tests.sh [playwright-test-args]
# Example: ./scripts/gui/run_gui_tests.sh --grep "smoke"
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
RESULTS_DIR="${REPO_ROOT}/.sandbox/playwright-results"

echo "=== Playwright GUI Test Runner ==="
echo "Repo:    ${REPO_ROOT}"
echo "Results: ${RESULTS_DIR}"
echo "Target:  http://localhost:3001 (Scribblios)"
echo ""

mkdir -p "${RESULTS_DIR}"

cd "${REPO_ROOT}"
npx playwright test --config=playwright.config.js "$@"

echo ""
echo "=== Done. Results written to ${RESULTS_DIR} ==="
