#!/usr/bin/env node
/**
 * memory_write.js — Write task outcome to Redis (named-flag interface)
 *
 * Usage: node memory_write.js --team <id> --task <task_id> --outcome <success|failure|unknown> --summary <text> [--learnings <text>]
 * Exit: Always 0
 */

'use strict';

const args = process.argv.slice(2);
const flags = {};

for (let i = 0; i < args.length; i++) {
  if (args[i].startsWith('--')) {
    const key = args[i].slice(2);
    flags[key] = args[i + 1] || '';
    i++;
  }
}

const MAX_LIST_SIZE = 50;

async function main() {
  let redis;
  try {
    const { team, task, outcome, summary, learnings } = flags;

    if (!team || !task) {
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

    const timestamp = new Date().toISOString();
    const normalizedOutcome = outcome || 'unknown';

    const entry = JSON.stringify({
      task_id: task,
      timestamp,
      outcome: normalizedOutcome,
      summary: (summary || 'no summary').slice(0, 300),
      key_learnings: (learnings || '').slice(0, 300),
    });

    const contextKey = `team:${team}:context`;
    const statsKey = `team:${team}:stats`;

    await redis.lpush(contextKey, entry);
    await redis.ltrim(contextKey, 0, MAX_LIST_SIZE - 1);

    // Update stats
    await redis.hincrby(statsKey, 'total_tasks', 1);
    await redis.hincrby(statsKey, `${normalizedOutcome}_count`, 1);
    await redis.hset(statsKey, 'last_task_at', timestamp);

    await redis.quit();
    process.exit(0);

  } catch (_err) {
    // Redis unavailable — silent fallback
    try { if (redis) await redis.quit(); } catch (_) {}
    process.exit(0);
  }
}

main();
