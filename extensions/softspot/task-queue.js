'use strict';

/**
 * TaskQueue - Compatibility wrapper for existing API
 * 
 * Preserves the current queue method names:
 * - enqueue(payload, meta?)
 * - dequeue(options?)
 * - complete(id, options?)
 * - fail(id, error?, options?)
 * - sweepExpired()
 * - getTask(id)
 * - listTasks(state?)
 * - stats()
 * 
 * Routes through the durable queue runtime.
 */

const { DurableQueue } = require('./runtime/durable-queue');
const { InitiativeRegistry } = require('./runtime/initiative-store');
const { EventStore } = require('./stores/event-store');
const { TaskStore } = require('./stores/task-store');
const { AttemptStore } = require('./stores/attempt-store');
const { InitiativeStore } = require('./stores/initiative-store');
const { workerId } = require('./runtime/ids');
const { createDatabase, runMigrations } = require('./storage/sqlite');
const path = require('path');

const DEFAULTS = {
  dbPath: path.join(__dirname, 'data', 'softspot.db'),
  leaseMs: 300000, // 5 minutes
  heartbeatIntervalMs: 60000,
  reclaimIntervalMs: 300000,
  allowUnlinkedTasks: true,
  requireInitiative: false,
  legacyCompatMode: true
};

const STATES = {
  QUEUED: 'QUEUED',
  ACTIVE: 'ACTIVE',
  DONE: 'DONE',
  FAILED: 'FAILED',
  EXPIRED: 'EXPIRED'
};

/**
 * @param {object} options
 * @param {string} [options.dbPath]
 * @param {number} [options.leaseMs]
 * @param {number} [options.now] - injectable clock for testing
 */
function createQueue(options = {}) {
  const opts = { ...DEFAULTS, ...options };
  
  const db = createDatabase(opts.dbPath);
  runMigrations(db);
  
  const eventStore = new EventStore(db);
  const taskStore = new TaskStore(db);
  const attemptStore = new AttemptStore(db);
  const initiativeStore = new InitiativeStore(db);
  const initiativeRegistry = new InitiativeRegistry(db, eventStore, opts.now);
  const durableQueue = new DurableQueue(db, opts);
  
  // Compatibility worker ID pool
  const workerPool = new Map();
  
  return {
    /**
     * Create a new initiative
     * @param {object} input
     * @returns {object}
     */
    createInitiative(input) {
      return initiativeRegistry.createInitiative(input);
    },
    
    /**
     * Get initiative by ID
     * @param {string} id
     * @returns {object|undefined}
     */
    getInitiative(id) {
      return initiativeRegistry.getInitiative(id);
    },
    
    /**
     * List initiatives
     * @param {object} input
     * @returns {Array}
     */
    listInitiatives(input) {
      return initiativeRegistry.listInitiatives(input);
    },
    
    /**
     * Enqueue a task (compatibility API)
     * @param {object|string} payload
     * @param {object} [meta]
     * @returns {object}
     */
    enqueue(payload, meta = {}) {
      const taskId = `task-${Date.now()}-${Math.random().toString(36).substr(2, 9)}`;
      
      const task = durableQueue.enqueueTask({
        id: taskId,
        payload,
        meta,
        legacyCompat: true
      });
      
      return task;
    },
    
    /**
     * Dequeue the next available task
     * @param {object} [options]
     * @returns {object|null}
     */
    dequeue(options = {}) {
      const workerIdVal = workerPool.get('compat') || workerId('compat-worker');
      if (!workerPool.has('compat')) {
        workerPool.set('compat', workerIdVal);
      }
      
      return durableQueue.claimNext({
        workerId: workerIdVal,
        leaseMs: options.leaseMs ?? DEFAULTS.leaseMs
      });
    },
    
    /**
     * Complete a task
     * @param {string} id
     * @param {object} [options]
     * @returns {object}
     */
    complete(id, options = {}) {
      const task = durableQueue.getTask(id);
      
      if (!task) {
        throw new Error(`Task not found: ${id}`);
      }
      
      if (task.state !== STATES.ACTIVE) {
        throw new Error(`Task ${id} is not ACTIVE (current state: ${task.state})`);
      }
      
      // Use task's original lease info
      return durableQueue.completeTask({
        taskId: id,
        workerId: task.leaseOwner || workerPool.get('compat'),
        leaseToken: task.leaseToken,
        result: options.result
      });
    },
    
    /**
     * Fail a task
     * @param {string} id
     * @param {Error|string} [error]
     * @param {object} [options]
     * @returns {object}
     */
    fail(id, error = null, options = {}) {
      const task = durableQueue.getTask(id);
      
      if (!task) {
        throw new Error(`Task not found: ${id}`);
      }
      
      if (task.state !== STATES.ACTIVE) {
        throw new Error(`Task ${id} is not ACTIVE (current state: ${task.state})`);
      }
      
      const errorMsg = error instanceof Error ? error.message : (error || 'unknown error');
      
      return durableQueue.failTask({
        taskId: id,
        workerId: task.leaseOwner || workerPool.get('compat'),
        leaseToken: task.leaseToken,
        error: errorMsg
      });
    },
    
    /**
     * Sweep expired tasks
     * @returns {object[]}
     */
    sweepExpired() {
      return durableQueue.sweepExpired();
    },
    
    /**
     * Get task by ID
     * @param {string} id
     * @returns {object|undefined}
     */
    getTask(id) {
      return durableQueue.getTask(id);
    },
    
    /**
     * List tasks, optionally filtered by state
     * @param {string} [state]
     * @returns {object[]}
     */
    listTasks(state) {
      return durableQueue.listTasks({ state });
    },
    
    /**
     * Get stats
     * @returns {object}
     */
    stats() {
      return durableQueue.stats();
    },
    
    /**
     * Reclaim expired leases
     * @param {object} [options]
     * @returns {object[]}
     */
    reclaimExpired(options) {
      return durableQueue.reclaimExpired(options);
    },
    
    /**
     * Heartbeat a task
     * @param {string} taskId
     * @param {number} [leaseMs]
     * @returns {object|null}
     */
    heartbeat(taskId, leaseMs) {
      const task = durableQueue.getTask(taskId);
      
      if (!task) {
        throw new Error(`Task not found: ${taskId}`);
      }
      
      if (task.state !== STATES.ACTIVE) {
        throw new Error(`Task ${taskId} is not ACTIVE`);
      }
      
      return durableQueue.heartbeat({
        taskId,
        workerId: task.leaseOwner,
        leaseToken: task.leaseToken,
        leaseMs: leaseMs ?? DEFAULTS.leaseMs
      });
    },
    
    /**
     * Access the underlying runtime
     */
    runtime: durableQueue,
    
    /**
     * Access the initiative registry
     */
    initiatives: initiativeRegistry,
    
    /**
     * Access the event store
     */
    events: eventStore,
    
    /**
     * Get all available states
     */
    STATES
  };
}

module.exports = { TaskQueue: createQueue, createQueue, STATES, DEFAULTS };
