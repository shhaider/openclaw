#!/usr/bin/env node
/**
 * memory_store.js — Store a task outcome into Redis for a team
 *
 * Usage: node memory_store.js <team_id> <task_id> <status:ok|fail> <summary>
 * Exit: Always 0
 */

'use strict';

const [,, teamId, taskId, status, ...summaryParts] = process.argv;
const summary = summaryParts.join(' ');

const MAX_ENTRIES = 20;

async function main() {
  let redis;
  try {
    if (!teamId || !taskId) {
      process.exit(0);
    }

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

    const outcome = (status === 'ok' || status === 'success') ? 'success' : 'failure';

    const entry = JSON.stringify({
      task_id: taskId,
      timestamp: new Date().toISOString(),
      outcome,
      summary: (summary || 'no summary').slice(0, 300),
    });

    const key = `team:${teamId}:context`;
    await redis.lpush(key, entry);
    await redis.ltrim(key, 0, MAX_ENTRIES - 1);

    await redis.quit();
    process.exit(0);

  } catch (_err) {
    // Redis unavailable or any error — silent exit
    try { if (redis) await redis.quit(); } catch (_) {}
    process.exit(0);
  }
}

main();
