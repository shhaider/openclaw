/**
 * memory_categories.js
 * OpenClaw Memory Categorization Layer
 *
 * Defines four memory categories — episodic, semantic, procedural, entity —
 * with TTL hints, priority, and a heuristic classifier (no LLM calls).
 */

'use strict';

// ---------------------------------------------------------------------------
// Category definitions
// ---------------------------------------------------------------------------

const CATEGORIES = {
  episodic: {
    name: 'episodic',
    description:
      'Time-bound memories tied to a specific event or moment. ' +
      'Examples: "User mentioned X on date Y", "User asked about Z yesterday". ' +
      'These decay over time as the event recedes into the past.',
    ttlDays: 30,
    priority: 2,
  },
  semantic: {
    name: 'semantic',
    description:
      'Concept or factual knowledge that is not tied to a specific event. ' +
      'Examples: "X is a concept meaning Y", "The capital of France is Paris". ' +
      'Long-lived; rarely needs expiry.',
    ttlDays: 365,
    priority: 3,
  },
  procedural: {
    name: 'procedural',
    description:
      'How-to knowledge: instructions, workflows, and step-by-step processes. ' +
      'Examples: "To do X, follow steps Y", "Deploy by running Z". ' +
      'Long-lived; updated when procedures change.',
    ttlDays: 365,
    priority: 3,
  },
  entity: {
    name: 'entity',
    description:
      'Structured facts about a person, place, organization, or other named entity. ' +
      'Examples: "Person X has email Y", "Org Z is headquartered in W". ' +
      'Long-lived; updated when attributes change.',
    ttlDays: 730,
    priority: 4,
  },
};

// ---------------------------------------------------------------------------
// Heuristic patterns for auto-classification
// ---------------------------------------------------------------------------

/**
 * Each entry: { category, patterns: RegExp[] }
 * Evaluated in order; first match wins.
 * Patterns are case-insensitive.
 */
const HEURISTIC_RULES = [
  // --- entity ---
  {
    category: 'entity',
    patterns: [
      // Possessive attribute: "Syed's email is X", "User's ID is Y"
      /[A-Za-z]+['']s\s+\w[\w\s]{0,20}\b(is|are|was|were)\b/i,
      // Proper noun + "is a <entity-type>": "Anthropic is a company"
      /\b[A-Z][a-z]+(?:\s+[A-Z][a-z]+)*\s+(is|are)\s+(a|an)\s+(company|organization|org|corporation|person|employee|ceo|founder|director|manager|city|country|region|place|location|service|system|tool|platform|product|team|project)\b/i,
      // Multi-word proper nouns + attribution verbs
      /\b[A-Z][a-z]+(?:\s+[A-Z][a-z]+)+\s+(is|are|has|have|works|lives|founded|runs|owns|based|located|headquartered)\b/,
      // "located in", "headquartered in", "based in" with a place
      /\b(company|organization|org|person|place|location|city|country|system|service)\b.*\b(located|headquartered|based)\s+in\b/i,
      // Explicit entity markers
      /\bentity\b/i,
      /\bprofile\b.*\b(of|for)\b/i,
      /\bcontact\s+(info|details|record)\b/i,
      // "email/phone/address/id is X" (not preceded by interaction verbs)
      /\b(email|phone|address|website|handle|username|telegram\s+id|user\s+id)\b.*\b(is|are)\b/i,
    ],
  },
  // --- procedural ---
  {
    category: 'procedural',
    patterns: [
      // how-to / steps
      /\b(how\s+to|steps?\s+(to|for)|instructions?\s+(to|for)|procedure|workflow|process|run\s+the|execute|deploy|install|configure|setup|set\s+up)\b/i,
      /\bto\s+\w+[\w\s]+,\s*(follow|use|run|execute|do)\b/i,
      // numbered/bulleted instructions
      /^\s*[1-9]\.\s+\w/m,
      /\b(first|then|next|finally|afterward|step\s+\d+)\b/i,
      /\b(command|script|function|method|endpoint|api call)\b.*\b(to|for)\b/i,
      /\bprocedur(e|al)\b/i,
    ],
  },
  // --- episodic ---
  {
    category: 'episodic',
    patterns: [
      // time references
      /\b(today|yesterday|last\s+(week|month|year|night)|this\s+(morning|afternoon|evening|week|month))\b/i,
      /\b(mentioned|said|asked|told|noted|reported|discussed|shared|complained|requested)\b/i,
      /\bon\s+\d{4}-\d{2}-\d{2}\b/,           // ISO date
      /\b\d{1,2}[\/\-]\d{1,2}[\/\-]\d{2,4}\b/, // common date formats
      /\b(just now|recently|earlier today|a moment ago|at \d{1,2}:\d{2})\b/i,
      /\b(happened|occurred|took place|was done|was completed)\b/i,
      /\bepisodic\b/i,
    ],
  },
  // --- semantic (catch-all for conceptual/definitional text) ---
  {
    category: 'semantic',
    patterns: [
      /\b(means?|is\s+defined\s+as|refers?\s+to|stands?\s+for|is\s+a\s+type\s+of|is\s+an?\s+(concept|term|idea|theory|principle|framework|model|paradigm))\b/i,
      /\b(definition|concept|term|terminology|glossary|meaning|synonym|antonym)\b/i,
      /\b(because|therefore|thus|hence|consequently|as\s+a\s+result)\b/i,
      /\bsemantic\b/i,
    ],
  },
];

// ---------------------------------------------------------------------------
// Public API
// ---------------------------------------------------------------------------

/**
 * Classify a memory text into one of the four categories.
 *
 * @param {string} text             The memory text to classify.
 * @param {string|null} explicitCategory  If provided and valid, returned as-is.
 * @returns {string} One of: 'episodic' | 'semantic' | 'procedural' | 'entity'
 */
function classifyMemory(text, explicitCategory = null) {
  if (explicitCategory && CATEGORIES[explicitCategory]) {
    return explicitCategory;
  }

  if (!text || typeof text !== 'string') {
    return 'semantic'; // safe default
  }

  for (const rule of HEURISTIC_RULES) {
    for (const pattern of rule.patterns) {
      if (pattern.test(text)) {
        return rule.category;
      }
    }
  }

  // Default fallback: semantic (general knowledge)
  return 'semantic';
}

/**
 * Return metadata for a given category.
 *
 * @param {string} category  One of the four category keys.
 * @returns {{ name: string, description: string, ttlDays: number, priority: number }}
 * @throws {Error} if category is unknown.
 */
function getCategoryMeta(category) {
  const meta = CATEGORIES[category];
  if (!meta) {
    throw new Error(
      `Unknown memory category: "${category}". ` +
      `Valid values: ${Object.keys(CATEGORIES).join(', ')}`
    );
  }
  return { ...meta };
}

/**
 * Return all category keys.
 * @returns {string[]}
 */
function listCategories() {
  return Object.keys(CATEGORIES);
}

module.exports = {
  CATEGORIES,
  classifyMemory,
  getCategoryMeta,
  listCategories,
};
