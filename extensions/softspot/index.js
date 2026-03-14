'use strict';

/**
 * SoftSpot OpenClaw Extension — entry point.
 *
 * Exposes the TaskQueue and team registry for use by the OpenClaw runtime.
 */

const { TaskQueue, STATES, DEFAULT_TTL_MS, MAX_RETRIES, backoffDelay } = require('./task-queue');
const teamRegistry = require('./team-registry.json');

module.exports = {
  // Plugin metadata
  id: 'softspot',
  version: require('./package.json').version,

  // Task queue factory — callers get a configured instance
  createQueue(options = {}) {
    return new TaskQueue(options);
  },

  // Team registry
  teamRegistry,

  // Re-exports
  TaskQueue,
  STATES,
  DEFAULT_TTL_MS,
  MAX_RETRIES,
  backoffDelay,
};
