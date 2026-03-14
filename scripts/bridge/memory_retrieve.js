#!/usr/bin/env node
/**
 * memory_retrieve.js — Retrieve recent task context for a team from Redis
 *
 * Usage: node memory_retrieve.js <team_id> <task_prompt_text>
 * Output: Formatted "Recent Task History" block, or empty string
 * Exit: Always 0
 */

'use strict';

const [,, teamId, ...promptParts] = process.argv;

if (!teamId) {
  // No args — silent exit
  process.exit(0);
}

const MAX_ENTRIES = 20;
const MAX_CHARS = 2000; // ~500 tokens

async function main() {
  let redis;
  try {
    const Redis = require('ioredis');
    redis = new Redis({
      host: 'localhost',
      port: 6379,
      connectTimeout: 3000,
      lazyConnect: true,
      enableOfflineQueue: false,
      maxRetriesPerRequest: 1,
    });

    await redis.connect();

    const key = `team:${teamId}:context`;
    const entries = await redis.lrange(key, 0, MAX_ENTRIES - 1);

    if (!entries || entries.length === 0) {
      await redis.quit();
      process.exit(0);
    }

    const lines = [];
    for (const entry of entries) {
      try {
        const obj = JSON.parse(entry);
        const ts = obj.timestamp ? obj.timestamp.slice(0, 16).replace('T', ' ') + 'Z' : '?';
        const icon = (obj.outcome === 'success' || obj.outcome === 'ok') ? '✅' : (obj.outcome === 'failure' || obj.outcome === 'fail') ? '❌' : '⚪';
        const taskRef = obj.task_id ? `TASK-${obj.task_id}` : 'TASK-?';
        const summary = (obj.summary || '').slice(0, 120);
        lines.push(`- [${ts}] ${taskRef} ${icon} ${summary}`);
      } catch (_) {
        // Malformed entry — skip
      }
    }

    if (lines.length === 0) {
      await redis.quit();
      process.exit(0);
    }

    // Build output, cap at MAX_CHARS
    let block = `## Recent Task History (team: ${teamId})\n`;
    let charCount = block.length;
    const includedLines = [];

    for (const line of lines) {
      if (charCount + line.length + 1 > MAX_CHARS) break;
      includedLines.push(line);
      charCount += line.length + 1;
    }

    block += includedLines.join('\n');
    block += `\n(showing ${includedLines.length} of ${lines.length} stored)\n\n`;

    process.stdout.write(block);
    await redis.quit();
    process.exit(0);

  } catch (_err) {
    // Redis unavailable or any error — silent fallback, empty output
    try { if (redis) await redis.quit(); } catch (_) {}
    process.exit(0);
  }
}

main();
