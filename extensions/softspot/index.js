'use strict';

/**
 * SoftSpot Extension - Phase 0B Durable Queue Runtime
 *
 * Exports:
 * - createQueue() - Compatibility wrapper
 * - createRuntime() - Direct runtime access
 * - TaskQueue - Alias for createQueue
 * - STATES - Task states
 * - DurableQueue - Runtime class
 * - InitiativeStore - Initiative repository
 * - EventStore - Event ledger repository
 */

const { createQueue, STATES } = require('./task-queue');
const { DurableQueue } = require('./runtime/durable-queue');
const { InitiativeStore, STATES as INIT_STATES, PRIORITIES } = require('./stores/initiative-store');
const { TaskStore, STATES as TASK_STATES } = require('./stores/task-store');
const { AttemptStore, STATES as ATTEMPT_STATES } = require('./stores/attempt-store');
const { EventStore, AGGREGATE_TYPES, ACTOR_TYPES, EVENT_TYPES } = require('./stores/event-store');
const { createDatabase, runMigrations, uuidv4 } = require('./storage/sqlite');
const { LeaseManager } = require('./runtime/lease-manager');
const { InitiativeRegistry, STATES as REGISTRY_STATES } = require('./runtime/initiative-store');
const { SoftSpotError, TaskNotFoundError, TaskNotActiveError, LeaseMismatchError, WorkerMismatchError, InitiativeNotFoundError, InitiativeRequiredError } = require('./runtime/errors');

module.exports = {
  // Main entry point
  createQueue,
  createRuntime: createQueue,
  
  // Alias
  TaskQueue: createQueue,
  
  // Runtime classes
  DurableQueue,
  LeaseManager,
  InitiativeRegistry,
  InitiativeStore,
  TaskStore,
  AttemptStore,
  EventStore,
  
  // Storage utilities
  createDatabase,
  runMigrations,
  uuidv4,
  
  // States
  STATES,
  INIT_STATES,
  TASK_STATES,
  ATTEMPT_STATES,
  REGISTRY_STATES,
  AGGREGATE_TYPES,
  ACTOR_TYPES,
  EVENT_TYPES,
  PRIORITIES,
  
  // Errors
  SoftSpotError,
  TaskNotFoundError,
  TaskNotActiveError,
  LeaseMismatchError,
  WorkerMismatchError,
  InitiativeNotFoundError,
  InitiativeRequiredError
};
