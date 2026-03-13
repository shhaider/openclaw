# TASKSPEC: SoftSpot 2 — Quote Mining Pipeline + Reentry Pass

**Risk Class:** HIGH  
**Complexity:** L3
**Branch:** softspot-2-quotes
**Worktree:** /home/claw/softspot-2-quotes

## Objective
Build a quote mining and injection system that takes articles from good to great by ensuring real people's words appear where they strengthen the narrative.

## Deliverables

### 1. Quote Mining in Research Phase
- During research (phase 02), extract direct quotes from all sources
- Store quotes in a structured format: `02e_QUOTES.json` with fields: quote_text, speaker, source_url, context, relevance_tags
- Mine quotes from: character sources, official guidelines, studies, interviews
- Target: extract ALL available quotes, let downstream passes select the best

### 2. Pipeline Reentry Mechanism
- Allow a completed draft to be sent back to a specific pipeline stage with custom feedback
- New API endpoint: `POST /api/projects/:id/reentry` with body: `{stage: "06_DRAFT", feedback: "..."}`
- The reentry feedback becomes part of the prompt context for that stage and all subsequent stages
- This is the mechanism for all 3 test variants below

### 3. Three Quote Injection Test Variants
Create 3 reentry prompts that can be selected from the GUI:
- **Variant A (Minimum):** "Every paragraph mentioning a real person must include at least one direct quote proving the point"
- **Variant B (Moderate):** "Include at least one quote per every two instances of a person being mentioned"
- **Variant C (Architect Decides):** Give the quote frequency decision to the Architect agent — if quotes were mined by the researcher, let the Architect decide placement; if not, send back to researcher to extract quotes from found sources

### 4. Organic Integration
- Agents should decide IF quotes belong — no artificial forcing
- Prompt the writer/editor to consider quotes, not mandate X per section
- Both character quotes AND official guideline quotes are valuable

## Constraints
- Must work with existing pipeline stages — no breaking changes
- Quote storage must be backward-compatible (old projects without quotes still work)
- Reentry mechanism must preserve all existing artifacts

## Verification
- Run pipeline with quote mining enabled — verify 02e_QUOTES.json is populated
- Test reentry with each of 3 variants on an existing completed project
- Verify quotes appear naturally in revised drafts
- Word count should not decrease through quote injection
