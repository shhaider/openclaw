/**
 * memory_categories.test.js
 * Tests for scripts/memory/memory_categories.js
 * Uses node:test (Node 18+)
 */

'use strict';

const { test, describe } = require('node:test');
const assert = require('node:assert/strict');
const {
  CATEGORIES,
  classifyMemory,
  getCategoryMeta,
  listCategories,
} = require('../scripts/memory/memory_categories');

// ---------------------------------------------------------------------------
// CATEGORIES constant
// ---------------------------------------------------------------------------

describe('CATEGORIES constant', () => {
  test('contains all four required keys', () => {
    assert.ok('episodic' in CATEGORIES);
    assert.ok('semantic' in CATEGORIES);
    assert.ok('procedural' in CATEGORIES);
    assert.ok('entity' in CATEGORIES);
  });

  test('each category has required fields', () => {
    for (const [key, meta] of Object.entries(CATEGORIES)) {
      assert.equal(meta.name, key, `name mismatch for ${key}`);
      assert.equal(typeof meta.description, 'string', `description missing for ${key}`);
      assert.equal(typeof meta.ttlDays, 'number', `ttlDays missing for ${key}`);
      assert.equal(typeof meta.priority, 'number', `priority missing for ${key}`);
      assert.ok(meta.ttlDays > 0, `ttlDays must be positive for ${key}`);
    }
  });

  test('episodic has shortest TTL', () => {
    assert.ok(CATEGORIES.episodic.ttlDays < CATEGORIES.semantic.ttlDays);
    assert.ok(CATEGORIES.episodic.ttlDays < CATEGORIES.procedural.ttlDays);
    assert.ok(CATEGORIES.episodic.ttlDays < CATEGORIES.entity.ttlDays);
  });

  test('entity has highest priority', () => {
    const priorities = Object.values(CATEGORIES).map(c => c.priority);
    assert.equal(Math.max(...priorities), CATEGORIES.entity.priority);
  });
});

// ---------------------------------------------------------------------------
// getCategoryMeta
// ---------------------------------------------------------------------------

describe('getCategoryMeta', () => {
  test('returns correct meta for episodic', () => {
    const meta = getCategoryMeta('episodic');
    assert.equal(meta.name, 'episodic');
    assert.equal(meta.ttlDays, 30);
    assert.equal(meta.priority, 2);
    assert.equal(typeof meta.description, 'string');
  });

  test('returns correct meta for semantic', () => {
    const meta = getCategoryMeta('semantic');
    assert.equal(meta.name, 'semantic');
    assert.ok(meta.ttlDays >= 365);
  });

  test('returns correct meta for procedural', () => {
    const meta = getCategoryMeta('procedural');
    assert.equal(meta.name, 'procedural');
    assert.ok(meta.ttlDays >= 365);
  });

  test('returns correct meta for entity', () => {
    const meta = getCategoryMeta('entity');
    assert.equal(meta.name, 'entity');
    assert.ok(meta.ttlDays >= 365);
    assert.ok(meta.priority >= 4);
  });

  test('returns a copy, not a reference to CATEGORIES', () => {
    const meta = getCategoryMeta('semantic');
    meta.ttlDays = 9999;
    assert.notEqual(CATEGORIES.semantic.ttlDays, 9999);
  });

  test('throws on unknown category', () => {
    assert.throws(
      () => getCategoryMeta('unknown'),
      /Unknown memory category/
    );
  });
});

// ---------------------------------------------------------------------------
// classifyMemory — explicit override
// ---------------------------------------------------------------------------

describe('classifyMemory — explicit category override', () => {
  test('honours explicit valid category', () => {
    assert.equal(classifyMemory('some text', 'entity'), 'entity');
    assert.equal(classifyMemory('some text', 'episodic'), 'episodic');
    assert.equal(classifyMemory('some text', 'procedural'), 'procedural');
    assert.equal(classifyMemory('some text', 'semantic'), 'semantic');
  });

  test('falls through to heuristic when explicitCategory is null', () => {
    // "yesterday" should trigger episodic
    assert.equal(classifyMemory('User asked about pricing yesterday', null), 'episodic');
  });

  test('falls through to heuristic when explicitCategory is invalid', () => {
    // invalid override → heuristic runs
    const result = classifyMemory('User mentioned this yesterday', 'bogus');
    assert.equal(result, 'episodic');
  });
});

// ---------------------------------------------------------------------------
// classifyMemory — episodic heuristics
// ---------------------------------------------------------------------------

describe('classifyMemory — episodic', () => {
  test('classifies "mentioned … yesterday" as episodic', () => {
    assert.equal(
      classifyMemory('User mentioned they are traveling to Berlin yesterday'),
      'episodic'
    );
  });

  test('classifies ISO date reference as episodic', () => {
    assert.equal(
      classifyMemory('The API was down on 2026-03-12'),
      'episodic'
    );
  });

  test('classifies "today" reference as episodic', () => {
    assert.equal(
      classifyMemory('User said they prefer dark mode during today session'),
      'episodic'
    );
  });

  test('classifies past interaction verb as episodic', () => {
    assert.equal(
      classifyMemory('User asked about Stripe pricing earlier this week'),
      'episodic'
    );
  });
});

// ---------------------------------------------------------------------------
// classifyMemory — semantic heuristics
// ---------------------------------------------------------------------------

describe('classifyMemory — semantic', () => {
  test('classifies definition sentence as semantic', () => {
    assert.equal(
      classifyMemory('A webhook is an HTTP callback triggered by an event in a source system'),
      'semantic'
    );
  });

  test('classifies "stands for" expansion as semantic', () => {
    assert.equal(
      classifyMemory('LLM stands for Large Language Model'),
      'semantic'
    );
  });

  test('classifies "refers to" sentence as semantic', () => {
    assert.equal(
      classifyMemory('Rate limiting refers to restricting the number of API calls per window'),
      'semantic'
    );
  });

  test('defaults to semantic for unclassifiable text', () => {
    assert.equal(classifyMemory('The sky is interesting.'), 'semantic');
  });
});

// ---------------------------------------------------------------------------
// classifyMemory — procedural heuristics
// ---------------------------------------------------------------------------

describe('classifyMemory — procedural', () => {
  test('classifies "how to" phrase as procedural', () => {
    assert.equal(
      classifyMemory('How to restart the OpenClaw gateway: run openclaw gateway restart'),
      'procedural'
    );
  });

  test('classifies numbered steps as procedural', () => {
    assert.equal(
      classifyMemory('Deploy by: 1. git pull 2. pnpm install 3. systemctl restart app'),
      'procedural'
    );
  });

  test('classifies "steps to" phrase as procedural', () => {
    assert.equal(
      classifyMemory('Steps to create a new skill: run init_task_project.sh'),
      'procedural'
    );
  });

  test('classifies "first … then … finally" pattern as procedural', () => {
    assert.equal(
      classifyMemory('First clone the repo, then install dependencies, finally run the tests'),
      'procedural'
    );
  });
});

// ---------------------------------------------------------------------------
// classifyMemory — entity heuristics
// ---------------------------------------------------------------------------

describe('classifyMemory — entity', () => {
  test('classifies person attribute sentence as entity', () => {
    assert.equal(
      classifyMemory("Syed's Telegram ID is 6313999288"),
      'entity'
    );
  });

  test('classifies "is an organization" as entity', () => {
    assert.equal(
      classifyMemory('Anthropic is a company focused on AI safety'),
      'entity'
    );
  });

  test('classifies "contact info" phrase as entity', () => {
    assert.equal(
      classifyMemory('Contact details for the support team: email support@example.com'),
      'entity'
    );
  });

  test('classifies location/country attribution as entity', () => {
    assert.equal(
      classifyMemory('The company is located in San Francisco, USA'),
      'entity'
    );
  });
});

// ---------------------------------------------------------------------------
// listCategories
// ---------------------------------------------------------------------------

describe('listCategories', () => {
  test('returns array of four category names', () => {
    const cats = listCategories();
    assert.ok(Array.isArray(cats));
    assert.equal(cats.length, 4);
    assert.ok(cats.includes('episodic'));
    assert.ok(cats.includes('semantic'));
    assert.ok(cats.includes('procedural'));
    assert.ok(cats.includes('entity'));
  });
});

// ---------------------------------------------------------------------------
// Edge cases
// ---------------------------------------------------------------------------

describe('classifyMemory — edge cases', () => {
  test('handles empty string gracefully', () => {
    const result = classifyMemory('');
    assert.ok(Object.keys(CATEGORIES).includes(result));
  });

  test('handles null text gracefully', () => {
    const result = classifyMemory(null);
    assert.ok(Object.keys(CATEGORIES).includes(result));
  });

  test('handles undefined text gracefully', () => {
    const result = classifyMemory(undefined);
    assert.ok(Object.keys(CATEGORIES).includes(result));
  });

  test('explicit category wins over strong heuristic signal', () => {
    // "yesterday" is a strong episodic signal, but explicit override is "semantic"
    assert.equal(classifyMemory('User said yesterday that X means Y', 'semantic'), 'semantic');
  });
});
