# Memory Categories

OpenClaw's memory system tags every stored memory with one of four categories. The category influences retrieval priority and decay (TTL). This document explains each category with examples and guidance.

---

## Overview

| Category    | Lifespan   | TTL (days) | Priority | Use Case                                      |
|-------------|------------ |-----------|----------|-----------------------------------------------|
| episodic    | Short-lived | 30        | 2        | Time-bound events, recent interactions        |
| semantic    | Long-lived  | 365       | 3        | Concepts, facts, definitions                  |
| procedural  | Long-lived  | 365       | 3        | Instructions, workflows, how-to knowledge     |
| entity      | Persistent  | 730       | 4        | People, places, orgs, named-entity attributes |

**Priority** is a retrieval hint (higher = surfaced first when multiple memories compete).

---

## Categories in Detail

### 1. Episodic

**What it is:** Memories tied to a specific moment, event, or interaction. These are inherently time-stamped and lose relevance as time passes.

**TTL:** 30 days (decays; should be reviewed or pruned after this window)

**Signature phrases:**
- "User mentioned X on [date]"
- "User asked about Y yesterday"
- "This morning the user complained about Z"
- "On 2026-03-14, the deployment failed"

**Examples:**
```
User mentioned they are traveling to Berlin next week.
User asked about Stripe pricing yesterday.
The API was down on 2026-03-12 at 14:00 UTC.
User said they prefer dark mode during today's session.
```

**Decay rationale:** These memories are most useful immediately after the event. After 30 days they are likely stale or superseded. Episodic memories may be promoted to semantic/entity if the pattern repeats.

---

### 2. Semantic

**What it is:** General conceptual knowledge — definitions, facts, and explanations not tied to a specific moment. Semantic memories are timeless in nature.

**TTL:** 365 days (long-lived; refresh when knowledge changes)

**Signature phrases:**
- "X is a concept meaning Y"
- "X refers to Y"
- "X is defined as Y"
- "X is a type of Y"

**Examples:**
```
A webhook is an HTTP callback triggered by an event in a source system.
LLM stands for Large Language Model.
Rate limiting means restricting the number of requests a client can make in a time window.
The CAP theorem states that a distributed system can provide at most two of: Consistency, Availability, Partition tolerance.
```

**Decay rationale:** Conceptual knowledge is stable but not immortal — terminology evolves, APIs change, standards are revised. An annual review is a reasonable cadence.

---

### 3. Procedural

**What it is:** Step-by-step instructions, workflows, commands, and how-to knowledge. Procedural memories answer the question *"how do I do X?"*

**TTL:** 365 days (long-lived; update when procedure changes)

**Signature phrases:**
- "To do X, follow steps Y"
- "Deploy by running Z"
- "First … then … finally"
- "The procedure for X is: 1. … 2. … 3. …"

**Examples:**
```
To restart the OpenClaw gateway: run `openclaw gateway restart`.
Deploy by: 1. git pull origin main 2. pnpm install 3. systemctl restart app.
To create a new skill: run `scripts/kernel/init_task_project.sh <slug> project`.
To transcribe audio: use the openai-whisper-api skill with the target file path.
```

**Decay rationale:** Procedures are tied to tool versions and infrastructure. After a year, commands or paths may have changed. Procedural memories should be revalidated after major upgrades.

---

### 4. Entity

**What it is:** Structured facts about a named entity — a person, place, organization, system, or other proper noun. Entity memories capture *attributes* of a subject.

**TTL:** 730 days (persistent; update when attributes change)

**Signature phrases:**
- "Person X has email Y"
- "Org Z is headquartered in W"
- "Service Y runs on port Z"
- "User X prefers Y"

**Examples:**
```
Syed's preferred Telegram chat ID is 6313999288.
The production server is ubuntu-8gb-hel1-1 at IP 10.x.x.x.
OpenClaw workspace is at /home/claw/clawd.
Stripe's webhook signing secret is stored in .env as STRIPE_WEBHOOK_SECRET.
```

**Decay rationale:** Entity facts are the most stable but not permanent — people change roles, servers get replaced, organizations restructure. A two-year TTL with proactive invalidation is the recommended approach.

---

## Auto-Classification

The `classifyMemory(text, explicitCategory)` function in `scripts/memory/memory_categories.js` applies keyword/pattern heuristics to assign a category automatically. Pass an explicit category to override the heuristic.

**Classification priority order (heuristics):**
1. **Entity** — detected first; proper noun + attribute patterns are specific
2. **Procedural** — how-to language, numbered steps, command keywords
3. **Episodic** — temporal language, past-tense interaction verbs
4. **Semantic** — catch-all for definitional/conceptual text; also the default fallback

---

## Usage

```js
const { classifyMemory, getCategoryMeta, CATEGORIES } = require('./scripts/memory/memory_categories');

// Auto-classify
classifyMemory('User mentioned they like dark mode yesterday');
// → 'episodic'

classifyMemory('A webhook is an HTTP callback triggered by an event');
// → 'semantic'

classifyMemory('To deploy, run: git pull && pnpm install && systemctl restart app');
// → 'procedural'

classifyMemory("Syed's Telegram ID is 6313999288");
// → 'entity'

// Get metadata
getCategoryMeta('episodic');
// → { name: 'episodic', description: '...', ttlDays: 30, priority: 2 }

// Override classification
classifyMemory('some ambiguous text', 'entity');
// → 'entity'
```

---

## Integration Notes

- **Storage:** When writing a memory, attach `category` and `ttlDays` from `getCategoryMeta()` to the memory record.
- **Retrieval:** Sort or weight results by `priority` when multiple memories compete.
- **Pruning:** A background job should expire memories whose `createdAt + ttlDays` is in the past.
- **Promotion:** If an episodic pattern repeats 3+ times, consider promoting it to semantic or entity.
