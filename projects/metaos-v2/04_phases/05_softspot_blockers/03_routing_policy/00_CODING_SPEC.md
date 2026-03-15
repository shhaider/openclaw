# SoftSpot Task Queue - Routing Policy Implementation

**Status**: coding-ready  
**Date**: 2026-03-14  
**Priority**: BLOCKER (SoftSpot foundation)  
**Codex-ready**: YES

---

## Objective

Implement routing policy to map tasks to correct teams. Currently team assignments are ignored.

---

## Deliverables

### Files to Create

1. `src/routing/policy.mjs` - Routing policy implementation
2. `src/routing/team_mapper.mjs` - Team responsibility mapper
3. `tests/routing/policy.test.mjs` - Unit tests

**Total new files**: 3

---

## Technical Specification

### Routing Rules

```javascript
// src/routing/policy.mjs
import { TeamMapper } from './team_mapper.mjs';

export class RoutingPolicy {
  constructor(teamMapper, defaultTeam = 'default') {
    this.mapper = teamMapper;
    this.defaultTeam = defaultTeam;
  }

  route(task) {
    // Rule 1: If team is specified, use it
    if (task.meta.team) {
      return task.meta.team;
    }

    // Rule 2: Match responsibilities to team
    if (task.payload.responsibilities) {
      const matchedTeam = this.mapper.matchTeam(task.payload.responsibilities);
      if (matchedTeam) {
        return matchedTeam;
      }
    }

    // Rule 3: Use default team
    return this.defaultTeam;
  }

  logRouting(task, selectedTeam) {
    console.log(`Routing task ${task.id} to team ${selectedTeam}`);
  }
}
```

### Team Mapper

```javascript
// src/routing/team_mapper.mjs
export class TeamMapper {
  constructor(teamRegistry) {
    this.registry = teamRegistry;
  }

  matchTeam(responsibilities) {
    const teams = this.registry.getAllTeams();
    
    for (const team of teams) {
      const score = this.calculateMatchScore(team, responsibilities);
      if (score > 0.5) { // Threshold for match
        return team.id;
      }
    }
    
    return null;
  }

  calculateMatchScore(team, responsibilities) {
    let score = 0;
    let total = 0;

    for (const req of responsibilities) {
      total++;
      if (team.responsibilities.includes(req)) {
        score++;
      }
    }

    return total === 0 ? 0 : score / total;
  }
}
```

---

## Acceptance Criteria

- [ ] Tasks with explicit team are routed to that team
- [ ] Tasks with responsibilities are matched to appropriate team
- [ ] Default team is used when no match found
- [ ] Routing decisions are logged

---

*Status: coding-ready.*
