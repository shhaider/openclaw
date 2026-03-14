/**
 * oc-memory-smoke: LanceDB store+recall smoke test runner
 *
 * Usage: node tests/memory_smoke_runner.mjs
 *
 * Requires:
 *   - @lancedb/lancedb at /home/claw/openclaw-live-dev/node_modules/@lancedb/lancedb
 *   - OpenAI API key (from openclaw.json env section or OPENAI_API_KEY env var)
 *   - Existing LanceDB at ~/.openclaw/memory/lancedb
 */

import { createRequire } from "node:module";
import { readFileSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import { randomUUID } from "node:crypto";

// ── Config ──────────────────────────────────────────────────────────────────

const LANCEDB_MODULE_PATH = "/home/claw/openclaw-live-dev/node_modules/@lancedb/lancedb/dist/index.js";
const OPENCLAW_CONFIG_PATH = join(homedir(), ".openclaw", "openclaw.json");
const DB_PATH = join(homedir(), ".openclaw", "memory", "lancedb");
const TABLE_NAME = "memories";
const EMBEDDING_MODEL = "text-embedding-3-small";
const VECTOR_DIM = 1536;
const SMOKE_TAG = "SMOKE_TEST_ENTRY";

// ── Helpers ─────────────────────────────────────────────────────────────────

function log(msg) {
  process.stdout.write(msg + "\n");
}

function getApiKey() {
  // 1. Environment variable
  if (process.env.OPENAI_API_KEY) return process.env.OPENAI_API_KEY;
  // 2. openclaw.json env section
  try {
    const cfg = JSON.parse(readFileSync(OPENCLAW_CONFIG_PATH, "utf8"));
    const key = cfg?.env?.OPENAI_API_KEY;
    if (key && typeof key === "string") return key;
  } catch (e) {
    // ignore
  }
  return null;
}

async function getEmbedding(text, apiKey) {
  const resp = await fetch("https://api.openai.com/v1/embeddings", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "Authorization": `Bearer ${apiKey}`,
    },
    body: JSON.stringify({ model: EMBEDDING_MODEL, input: text }),
  });
  if (!resp.ok) {
    const err = await resp.text();
    throw new Error(`OpenAI embeddings error ${resp.status}: ${err}`);
  }
  const data = await resp.json();
  return data.data[0].embedding;
}

// ── Main ─────────────────────────────────────────────────────────────────────

async function main() {
  log("=== oc-memory-smoke: LanceDB store+recall ===\n");

  // 1. API key
  const apiKey = getApiKey();
  if (!apiKey) {
    log("SKIP: OPENAI_API_KEY not found in environment or openclaw.json");
    process.exit(2);
  }
  log(`[✓] OpenAI API key found (${apiKey.slice(0, 10)}...)`);

  // 2. Load LanceDB
  let lancedb;
  try {
    const require = createRequire(import.meta.url);
    lancedb = require(LANCEDB_MODULE_PATH);
    log(`[✓] @lancedb/lancedb loaded from ${LANCEDB_MODULE_PATH}`);
  } catch (err) {
    // Try ESM dynamic import as fallback
    try {
      lancedb = await import(LANCEDB_MODULE_PATH);
      log(`[✓] @lancedb/lancedb loaded (ESM) from ${LANCEDB_MODULE_PATH}`);
    } catch (err2) {
      log(`FAIL: Cannot load @lancedb/lancedb: ${err2.message}`);
      process.exit(1);
    }
  }

  // 3. Connect to DB
  let db;
  try {
    db = await lancedb.connect(DB_PATH);
    const tables = await db.tableNames();
    log(`[✓] Connected to LanceDB at ${DB_PATH} (tables: ${tables.join(", ") || "(none)"})`);
  } catch (err) {
    log(`FAIL: Cannot connect to LanceDB at ${DB_PATH}: ${err.message}`);
    process.exit(1);
  }

  // 4. Get or create table
  let table;
  const existingTables = await db.tableNames();
  const smokeText = `Smoke test entry ${SMOKE_TAG}: LanceDB store+recall verification at ${new Date().toISOString()}`;
  const testId = randomUUID();

  try {
    if (existingTables.includes(TABLE_NAME)) {
      table = await db.openTable(TABLE_NAME);
      log(`[✓] Opened existing table '${TABLE_NAME}' (${await table.countRows()} rows)`);
    } else {
      // Create schema by inserting a placeholder and deleting it
      log(`[!] Table '${TABLE_NAME}' not found — creating...`);
      const schemaVec = new Array(VECTOR_DIM).fill(0);
      table = await db.createTable(TABLE_NAME, [
        { id: "__schema__", text: "", vector: schemaVec, importance: 0, category: "other", createdAt: 0 },
      ]);
      await table.delete('id = "__schema__"');
      log(`[✓] Table '${TABLE_NAME}' created`);
    }
  } catch (err) {
    log(`FAIL: Table setup error: ${err.message}`);
    process.exit(1);
  }

  // 5. Generate embedding for smoke text
  log(`\n[→] Generating embedding for smoke entry...`);
  let smokeVector;
  try {
    smokeVector = await getEmbedding(smokeText, apiKey);
    log(`[✓] Embedding generated (dim=${smokeVector.length})`);
  } catch (err) {
    log(`FAIL: Embedding generation failed: ${err.message}`);
    process.exit(1);
  }

  // 6. Store smoke entry
  log(`[→] Storing smoke entry (id=${testId})...`);
  try {
    await table.add([{
      id: testId,
      text: smokeText,
      vector: smokeVector,
      importance: 0.9,
      category: "fact",
      createdAt: Date.now(),
    }]);
    log(`[✓] Stored smoke entry`);
  } catch (err) {
    log(`FAIL: Store failed: ${err.message}`);
    process.exit(1);
  }

  // 7. Recall by semantic query
  const recallQuery = "LanceDB smoke test verification entry";
  log(`\n[→] Recalling by semantic query: "${recallQuery}"...`);
  let recallVector;
  try {
    recallVector = await getEmbedding(recallQuery, apiKey);
  } catch (err) {
    log(`FAIL: Recall embedding failed: ${err.message}`);
    // Cleanup
    await table.delete(`id = '${testId}'`).catch(() => {});
    process.exit(1);
  }

  let results;
  try {
    results = await table.vectorSearch(recallVector).limit(5).toArray();
  } catch (err) {
    log(`FAIL: Vector search failed: ${err.message}`);
    await table.delete(`id = '${testId}'`).catch(() => {});
    process.exit(1);
  }

  // 8. Check if smoke entry is in results
  const found = results.find((r) => r.id === testId);
  if (found) {
    const distance = found._distance ?? "n/a";
    const score = typeof found._distance === "number" ? (1 / (1 + found._distance)).toFixed(4) : "n/a";
    log(`[✓] Smoke entry found in recall results (distance=${distance}, score=${score})`);
  } else {
    log(`[!] Smoke entry NOT in top-5 results. All results:`);
    results.forEach((r, i) => log(`    [${i}] id=${r.id} score=${(1/(1+(r._distance??0))).toFixed(4)} text="${String(r.text).slice(0,60)}"`));
  }

  // 9. Cleanup smoke entry
  try {
    await table.delete(`id = '${testId}'`);
    log(`[✓] Smoke entry cleaned up`);
  } catch (err) {
    log(`[!] Cleanup warning: ${err.message}`);
  }

  // 10. Final verdict
  log("\n" + "=".repeat(50));
  if (found) {
    log("RESULT: PASS — LanceDB store+recall works correctly");
    process.exit(0);
  } else {
    log("RESULT: FAIL — Smoke entry not found in recall results (check embedding/indexing)");
    process.exit(1);
  }
}

main().catch((err) => {
  process.stderr.write(`Unhandled error: ${err.stack || err.message}\n`);
  process.exit(1);
});
