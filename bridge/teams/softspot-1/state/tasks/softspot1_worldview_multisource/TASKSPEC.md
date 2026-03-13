# TASKSPEC: Worldview Multi-Source Integration and WKG Scoring Rubric

## Priority: HIGH
## Complexity: L3

## Problem:
Worldview currently draws from a SINGLE worldview.md document. It should draw from:
1. VoiceVault corpus (user's blog posts, 40 docs imported)
2. User archives
3. User writing samples
4. Structured worldview document

Additionally, implement a scoring rubric for how well the worldview is represented in the final writing.

## Requirements:
1. Modify runWorldviewExtract() in phase_handlers.js to pull from multiple sources
2. Query VoiceVault for user's argument patterns, evidence preferences, and thinking style
3. Create a WKG (Worldview Knowledge Graph) scoring rubric
4. The scoring rubric evaluates: ontological consistency, framing alignment, epistemic stance match, value alignment, argument architecture match
5. Add worldview_score to draft_evaluation stage output
6. Display worldview_score in GUI article viewer

## Files:
- phase_handlers.js: runWorldviewExtract() function
- voicevault/: User corpus data
- spec/agents/04_worldview_extractor.md: Worldview spec
