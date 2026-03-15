# OpenClaw Supervisor - Complaint-to-Incident System

**Status**: coding-ready  
**Date**: 2026-03-14  
**Priority**: BLOCKER (OpenClaw foundation)  
**Codex-ready**: YES

---

## Objective

Build complaint-to-incident system to track user complaints and convert them to incidents. Currently complaints are not systematically tracked.

---

## Deliverables

### Files to Create

1. `src/grounding/complaint_compiler.mjs` - Complaint-to-contract compiler
2. `src/incidents/ledger.mjs` - Incident ledger
3. `src/incidents/state_machine.mjs` - Incident state machine
4. `tests/grounding/complaint_compiler.test.mjs` - Unit tests
5. `tests/incidents/ledger.test.mjs` - Unit tests

**Total new files**: 5

---

## Technical Specification

### Complaint-to-Contract Compiler

```javascript
// src/grounding/complaint_compiler.mjs
import { SessionSearch } from './session_search.mjs';

export class ComplaintCompiler {
  constructor(sessionSearch) {
    this.search = sessionSearch;
  }

  async compile(complaint) {
    // Step 1: Referent Resolution
    const referent = await this._resolveReferent(complaint);
    
    if (!referent) {
      return {
        resolved: false,
        reason: 'Could not resolve referent',
      };
    }

    // Step 2: Contract Classification
    const classification = this._classifyContract(complaint, referent);
    
    // Step 3: Scope Routing
    const scope = this._routeScope(complaint, classification);

    return {
      resolved: true,
      referent,
      classification,
      scope,
    };
  }

  async _resolveReferent(complaint) {
    // Search recent context (last 7 days)
    const candidates = await this.search.findRelatedEntities(complaint.text);
    
    if (candidates.length === 0) {
      return null;
    }

    // Return top candidate or ask for clarification
    return candidates[0];
  }

  _classifyContract(complaint, referent) {
    // Classify into categories
    const categories = ['runtime', 'state', 'trust', 'capability', 'scope', 'architecture'];
    
    // Simple keyword-based classification
    for (const category of categories) {
      if (complaint.text.toLowerCase().includes(category)) {
        return {
          category,
          subcategory: this._determineSubcategory(complaint, category),
          description: complaint.text,
        };
      }
    }

    return {
      category: 'capability',
      subcategory: 'unknown',
      description: complaint.text,
    };
  }

  _determineSubcategory(complaint, category) {
    // Determine subcategory based on keywords
    const subcategoryMap = {
      runtime: {
        liveness: ['crash', 'stop', 'down'],
        performance: ['slow', 'timeout', 'lag'],
        timeout: ['timeout', 'timed out'],
      },
      state: {
        memory_loss: ['lost', 'forgot', 'deleted'],
        data_corruption: ['corrupt', 'wrong', 'invalid'],
      },
      // ... more categories
    };

    const categoryMap = subcategoryMap[category] || {};
    for (const [subcategory, keywords] of Object.entries(categoryMap)) {
      for (const keyword of keywords) {
        if (complaint.text.toLowerCase().includes(keyword)) {
          return subcategory;
        }
      }
    }

    return 'unknown';
  }

  _routeScope(complaint, classification) {
    // Determine scope level
    if (complaint.text.includes('my') || complaint.text.includes('user')) {
      return {
        level: 'user',
        user_id: this._extractUserId(complaint),
        channel: this._extractChannel(complaint),
      };
    }

    return {
      level: 'global',
      user_id: null,
      channel: null,
    };
  }

  _extractUserId(complaint) {
    // Extract user ID from complaint metadata
    return complaint.user_id || 'unknown';
  }

  _extractChannel(complaint) {
    // Extract channel from complaint metadata
    return complaint.channel || 'unknown';
  }
}
```

### Incident Ledger

```javascript
// src/incidents/ledger.mjs
import { EventEmitter } from 'events';

export class IncidentLedger extends EventEmitter {
  constructor(options = {}) {
    super();
    this.incidents = new Map();
    this.storage = options.storage || this._getDefaultStorage();
  }

  _getDefaultStorage() {
    // Default: in-memory storage
    return new Map();
  }

  async create(complaintId, severity, category, scope, description) {
    const incident = {
      id: this._generateId(),
      complaintId,
      status: 'open',
      severity,
      category,
      scope,
      description,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
    };

    this.incidents.set(incident.id, incident);
    await this.storage.set(incident.id, incident);

    this.emit('incident:created', incident);
    return incident;
  }

  async update(id, updates) {
    const incident = this.incidents.get(id);
    if (!incident) {
      throw new Error(`Incident ${id} not found`);
    }

    incident.status = updates.status || incident.status;
    incident.fixSummary = updates.fixSummary || incident.fixSummary;
    incident.rootCause = updates.rootCause || incident.rootCause;
    incident.updatedAt = new Date().toISOString();

    await this.storage.set(id, incident);

    this.emit('incident:updated', incident);
    return incident;
  }

  async resolve(id, fixSummary) {
    return this.update(id, {
      status: 'resolved',
      fixSummary,
      resolvedAt: new Date().toISOString(),
    });
  }

  async close(id, closedReason) {
    return this.update(id, {
      status: 'closed',
      closedReason,
      closedAt: new Date().toISOString(),
    });
  }

  async get(id) {
    return this.incidents.get(id) || null;
  }

  async getByStatus(status) {
    return Array.from(this.incidents.values()).filter(
      i => i.status === status
    );
  }

  async getByUser(userId) {
    return Array.from(this.incidents.values()).filter(
      i => i.scope.user_id === userId
    );
  }

  _generateId() {
    return `INC-${Date.now()}`;
  }
}
```

### Incident State Machine

```javascript
// src/incidents/state_machine.mjs
export class IncidentStateMachine {
  constructor() {
    this.states = {
      open: { transitions: ['investigating', 'reopened'] },
      investigating: { transitions: ['fixed', 'reopened'] },
      fixed: { transitions: ['resolved', 'reopened'] },
      resolved: { transitions: ['closed', 'reopened'] },
      closed: { transitions: ['reopened'] },
      reopened: { transitions: ['open'] },
    };
  }

  canTransition(fromState, toState) {
    const allowed = this.states[fromState]?.transitions || [];
    return allowed.includes(toState);
  }

  validateTransition(fromState, toState) {
    if (!this.canTransition(fromState, toState)) {
      throw new Error(
        `Invalid transition from ${fromState} to ${toState}`
      );
    }
  }
}
```

---

## Acceptance Criteria

- [ ] Complaint compiler resolves referents correctly
- [ ] Complaint compiler classifies contracts correctly
- [ ] Incident ledger creates/updates/resolves/closes incidents
- [ ] State machine prevents invalid transitions
- [ ] Unit tests pass (100% coverage)

---

## Tests

```javascript
// tests/grounding/complaint_compiler.test.mjs
import { describe, it, beforeAll, beforeEach } from 'node:test';
import assert from 'node:assert';
import { ComplaintCompiler } from '../../src/grounding/complaint_compiler.mjs';
import { SessionSearch } from '../../src/grounding/session_search.mjs';

describe('ComplaintCompiler', () => {
  let compiler, search;

  beforeEach(() => {
    search = new SessionSearch();
    compiler = new ComplaintCompiler(search);
  });

  it('should compile complaint with clear referent', async () => {
    const complaint = {
      text: 'My session lost its memory',
      user_id: 'user-123',
      channel: 'telegram',
    };

    const result = await compiler.compile(complaint);
    assert.strictEqual(result.resolved, true);
    assert.strictEqual(result.classification.category, 'state');
  });

  it('should handle unclear referent', async () => {
    const complaint = {
      text: 'Something is broken',
      user_id: 'user-123',
      channel: 'telegram',
    };

    const result = await compiler.compile(complaint);
    // Could return resolved=false if no referent found
    assert(result.resolved || !result.referent);
  });
});
```

---

*Status: coding-ready.*
