# Scribblios — Comprehensive Product & Pipeline Roadmap

**Last Updated:** March 12, 2026

---

## Completed ✅

### GUI & Infrastructure
- **27-Step AI Content Pipeline** — Full investigative journalism engine with 22 specialized agents
- **3-Pane GUI** — Sidebar navigation, main content area, collapsible right panel (chat, artifacts, pipeline, files)
- **Article Management** — Create, view, search, sort articles with real-time pipeline status
- **Article Viewer** — Markdown rendering with artifact tabs (research, outlines, source ledger, section cards, final)
- **Multi-Form Article Types** — Investigative Narrative, Five-Boxes Feature, Hourglass, Narrative Reveal, Character Ladder, Reported Profile, Reported Essay, Contrarian Explainer, Character Ladder, Character Reveal, Long-Form Blog Post, Op-Ed/Opinion, Analytical Deep-Dive, Newsletter Feature (14 forms total)
- **Research Intensity Levels** — Light, Standard, Heavy
- **Agent Chat System** — Auto-routed or manual agent selection for in-app conversations
- **Settings & API Keys** — Provider dashboard links, show/hide key values, clickable provider links
- **9 Color Themes + Dark Mode** — Default, Sage-Tan (brand), Desert Bloom, Ocean Mist, Lavender Dusk, Slate Ink, Midnight, Rosewood, Forest Floor — each with dark mode variant and sun/moon toggle
- **Stale Status Detection** — Auto-corrects "running" status when pipeline is no longer active
- **Soft-Delete Trash System** — Custom confirm modal, multi-select bulk operations, restore, permanent delete
- **Profile System** — Agent profiles for pipeline configuration
- **Archive Browser** — File listing and management
- **Flash-Free Theme + Dark Mode Loading** — Inline script prevents flicker on reload for both theme and dark mode
- **Global Theme-Aware Hover Colors** — All hover/focus states use CSS variables across all themes
- **Single-User Login** — Login page, session-based auth, "Remember me", sign out, change password
- **Live Stream Viewer** — Real-time SSE streaming of pipeline agent output with auto-scroll, scroll lock, connection management, and live token display. Includes `pipeline_events.js` event bus, `makeStreamingOnChunk` helper, and stream-to-disk crash recovery via `streamCheckpointPath` in `agent_runner.js`
- **Scribbli Agent** — Single AI chat agent replacing 6 specialist agents, with 11 tools (edit_agent_prompt, rollback_agent_prompt, search_project_files, read_project_file, get_pipeline_config, update_pipeline_config, remember, recall, forget, get_project_context, list_writing_profiles). JSON response format, persistent memory, conversation history, tool-use architecture
- **Security & Stability Remediation (March 12)** — Multi-agent code review identified 43 issues across frontend, backend, and pipeline files. 21 CRITICAL/HIGH fixes deployed: auth on all Scribbli endpoints, path traversal prevention, symlink checks, history file size cap (500KB), error message sanitization, instruction length limits, memory key/value validation, SSE race condition fix, HTTP status checks, `appendStreamToken` O(n) performance fix (createTextNode), display property reset fixes, clearInterval on mode switch, scroll lock reset. Commit `b70a8c2` on `feat/medium-severity-remediation`

### Pipeline (Phase A: Minimum Viable Pipeline) ✅
- Core agents: Intake Clerk, Researcher, Source Analyst, Architect, Writer, Copy Editor, Cold Reader, Packager, Evaluator
- Sequential Router, Project Manifest, Config loader, Supervisor
- Source lanes: web_search, pubmed, scholar, openalex, youtube_transcript, dossier, scraping
- Mode A with tone sliders (7 sliders: formality, energy, humor, lyricism, directness, warmth, surprise)
- 10 voice presets (calm_analytical, warm_explainer, investigative, conversational, contrarian, narrative_literary, urgent_advocate, clinical_detached, taibbi_gonzo, snarky_essayist)
- Human gates at steps 2, 3, 5
- Cold Read Stage 1
- Section-level file isolation
- P0/P1/P2 patches applied (source ledger, section cards, dossiers, scholar fallback, OpenAlex relevance, cross-section dedup)
- Gateway decoupling (OpenRouter direct)
- Structural failure detection
- Validation run: 13/13 phases, all prose, zero refusals

### Multi-User Support ✅
- User registration (signup page with admin approval flow)
- Password hashing (bcrypt)
- Session-based auth with extended TTL for "Remember me" using persistent sessions (session-file-store)
- Password reset (admin-initiated)
- Per-user project directories (`runs_v2/{username}/...`)
- Per-user trash directories
- Per-user API key storage
- Per-user settings and theme preferences
- Per-user agent profiles
- Admin dashboard for user management (approve, disable, delete users)
- Admin password reset for any user
- Usage stats per user (project counts, active pipelines)
- 59 existing projects migrated from flat `runs_v2/` into per-user directories
- API keys and custom options migrated to per-user storage
- Old manifest migration to user-scoped paths

### Pipeline Quality Improvements ✅
- EISDIR bug fix globally
- Generate button fix (user-scoped project creation)
- Trash view migration to per-user isolation
- Pipeline quality fix: cardsFromOutline now parses LLM section cards properly
- Stop/Resume pipeline functionality (new stop endpoint, abort signal, UI button)
- See-through UI fix (text bleeding behind tabs)
- Landing page route fix (root URL serves landing for visitors, dashboard for authenticated)
- Sidebar navigation fix: CSS specificity bug (`.tab-page#tab-article` display:flex override) causing article tab to bleed through all other tabs
- HTML nesting fix: Profiles `<a>` tag missing closing tag, causing Trash link to nest inside it
- Missing `tab-trash` div added to HTML
- Pipeline auto-recovery on server restart (resumes interrupted pipelines)
- **Background project refresh** — Sidebar and dashboard stay updated even when navigating away from pipeline tab (5-second background polling while any pipeline is running)
- **Stop pipeline instant-green fix** — UI immediately shows "stopping" state, prevents flash of all-green dots on stop
- **Interrupted step tracking** — Stopped steps marked as "interrupted" (not "pending"), preserves information about what was running when stopped
- **Source reference resolution in final output** — `[V1]`, `[V2]` etc. source IDs resolved to sequential `[1]`, `[2]` footnotes with full references section appended; section card metadata (`**Job:**`, `**Deploy:**`, etc.) stripped from final article
- **FAQ copy updates** — 4 answers rewritten (agent capabilities, source verification, style control, content lengths to 150K words)
- **Waitlist system** — Server-side API, modal UI, inline CTA form, duplicate detection, JSON storage
- **Stale status detection** — Improved detectRealStatus with manifest age check, stalled CSS badge, poll for stopping state
- **Signup/login stats** — 9 → 14 Article Forms on both pages
- **Version preservation on reruns (6f.7)** — Before re-running a pipeline, current output archived to `versions/v1/`, `v2/` etc. with manifest snapshot; versions API for listing and reading old outputs
- **Pipeline auto-recovery fix** — Fixed `updated_at` vs `updatedAt` field name mismatch in recovery code; fallback to file mtime; stale pipelines now "stopped" (resumable) not "failed"

### Research Capabilities ✅
- Web search snippet extraction from DuckDuckGo
- Meta-response guard on editing passes

### Branding & Rebrand ✅
- Dashboard rebranded from "ClawCodex Content Engine" to "Scribblios"
- Sage green accent colors (#6B8F71) replacing default blue throughout CSS
- CSS variables updated: --accent, --accent-dark, --accent-rgb, --accent-light, --running-bg
- Browser tab titles updated
- All page headers and labels updated

### Google OAuth ✅
- passport-google-oauth20 integration deployed
- "Continue with Google" button on login/signup pages
- Auto-create account on first Google login
- Email as primary identifier (username auto-generated from email prefix)
- OAuth credentials configured in .env (Client ID: 1020371390664-vvbb7sa6ibc8nncpogc6itmds89nhbat)
- Callback URL: https://scribblios.com/auth/google/callback
- **Pending:** Publish OAuth consent screen in GCP (Auth Platform > Branding > Publish App)

### Landing Page ✅
- Hero: "A 22-agent newsroom for every writer"
- Badge: "22 AI agents. 27 pipeline steps. Zero prompting required."
- 6 unique feature cards: Multi-Platform Sourcing, 22-Agent Pipeline, Voice Cloning & Style Matching, Character Dossier System, Worldview & Analytical Framework, Post-Publish Feedback Loops
- Stats: 12+ Source Platforms, 27 Pipeline Steps, 22 AI Agents
- Sage/tan/cream brand colors with Inter + Newsreader fonts
- CTA buttons to signup
- ~~Hero screenshot~~ ✅ — Puppeteer-captured dashboard screenshot deployed at `/landing/hero-screenshot.png`
- Privacy Policy page at `/privacy` ✅
- Terms of Service page at `/tos` ✅
- **Pending:** Replace hero image with marketing-friendly profile (mainstream apolitical blog writer, showing artifact page or finished article with embedded image)

---

## Phase 2: Multi-User Support ✅ *(Complete)*

**Goal:** Multiple users can sign up, log in, and have isolated workspaces.

All objectives for this phase have been completed:
- User registration, password hashing, session-based auth with "Remember me"
- Per-user data isolation (projects, trash, API keys, settings, profiles)
- Admin dashboard and user management
- Data migration from single-user to multi-user structure

---

## Phase 3: Email Verification & OAuth *(Partially Complete)*

**Goal:** Replace admin approval flow with self-service email verification and social login.

### Google OAuth ✅
- ~~Email as username (no separate username field)~~ ✅
- ~~Google social login integration~~ ✅
- ~~Automatic signup on first Google login~~ ✅
- ~~Link Google account to existing email-based account~~ ✅
- **Remaining:** Publish OAuth consent screen (user action in GCP)

### Email Verification *(Pending — needs SMTP credentials)*
- Replace admin approval with email verification flow
- Nodemailer integration coded (supports Gmail SMTP or AWS SES)
- Set up SPF/DKIM/DMARC for domain (thedoc@mygotodoc.com)
- Verify email before account activation
- Resend verification email option
- **Blocker:** Need Gmail App Password or AWS SES credentials in .env

---

## Phase 3b: Engine Reliability & Bug Fixes *(Concurrent)*

**Goal:** Ensure the engine works reliably without bugs so we can show it to other people and have them try it out.

### Quality Assurance
- Full end-to-end testing across all article types
- Pipeline quality: all passes working correctly
- Stop/Resume: fully functional and tested
- Regenerate all: all working without edge cases
- Section cards parsing correctly
- Source ledger accuracy
- No stale status detection bugs

### Testing Coverage
- Test each of 9 article forms end-to-end
- Test with different research intensity levels
- Test stop/resume at various pipeline stages
- Test form regeneration with modified settings

---

## Phase 4: Public Landing Page + Subpages *(Partially Complete)*

**Goal:** Professional marketing site at scribblios.com modeled after Jenni.ai, app lives at scribblios.com/app.

### Landing Page (scribblios.com) ✅
- ~~Hero section with headline, subheadline, CTA button~~ ✅
- **Hero image:** Reporter-type guy on sofa with tablet and dog (Clark Kent vibe) — **Pending: upload to VPS**
- ~~Tagline focused on long-form writing niche (not journalism-specific)~~ ✅
- Trust/credibility section — **Pending**
- ~~Features grid (2-column cards with icons/screenshots)~~ ✅ (rewritten with 6 unique differentiators)
- ~~How It Works section (3-step visual flow)~~ ✅
- ~~Use cases grid~~ ✅
- ~~Testimonial/quote section~~ ✅
- ~~FAQ accordion~~ ✅
- ~~Final CTA with email capture~~ ✅
- ~~Footer with links~~ ✅

### Subpages *(Pending)*
- **/pricing** — Plans and tiers (placeholder for now)
- **/about** — Mission, team, story
- **/contact** — Contact form

### Technical
- ~~Static HTML/CSS/JS~~ ✅ (served by Express, not separate Nginx)
- ~~App served at root path for authenticated, landing for visitors~~ ✅
- ~~Sage (#6B8F71) and Tan (#C9A96E) brand colors throughout~~ ✅
- Mobile-responsive design — **Needs testing**
- ~~SSL/HTTPS~~ ✅ — nginx + Let's Encrypt, auto-renewal

---

## Phase 5: Dashboard Title Update ✅ *(Complete)*

**Goal:** Rebrand internal dashboard from "ClawCodex Content Engine" to "Scribblios".

- ~~Update all references throughout the UI~~ ✅
- ~~Update browser tab titles~~ ✅
- ~~Update page headers and labels~~ ✅
- ~~Update in onboarding flows~~ ✅

---

## Phase 6: Research Pipeline Optimization *(HIGH PRIORITY)*

**Goal:** Structured approach to research depending on depth and writing type. Dedicate an optimization sprint to rethink the research methodology.

### Research Strategy Design
- **Core Question:** How would a real researcher approach it step by step?
- Understand each source's role in the research pipeline:
  - Some sources help map connections and find prominent people in a field
  - Others give you actual articles, data, and statistics
  - Different sources serve different purposes at different stages
- Design research workflow by research intensity:
  - Light: Quick surface-level sources
  - Standard: Balanced sources and depth
  - Heavy: Deep dives, primary sources, expert interviews
- Tailor research approach based on article type:
  - Investigative pieces: emphasize primary sources, interviews, data
  - Explainers: emphasize accessible summaries and educational sources
  - Opinion pieces: mix data sources with framing materials
  - Features: emphasize interviews, anecdotes, and human interest sources

### Implementation
- Update Researcher agent to implement new pipeline
- Modify source selection logic per intensity and article type
- Refactor source lane usage and ordering
- Test on real articles to validate approach

### Validation
- Compare research quality at each intensity level
- Verify sources are appropriate for article type
- Measure research efficiency (time to gather sources vs. article quality)

---

## Phase 6b: Pipeline UX Overhaul *(HIGH PRIORITY — requested March 11)*

**Goal:** The pipeline screen needs to feel like a live editorial dashboard, not a log viewer. These are the most-requested improvements from active use.

### 6b.1: Live Artifact Viewing
- Click on any artifact as it's created during a pipeline run to read it in real-time
- Artifact panel slides in from the right or opens in a split view
- Markdown artifacts rendered with proper formatting
- JSON artifacts displayed with syntax highlighting and collapsible sections
- Artifact list updates live as new artifacts are produced

### 6b.2: Pipeline Pause/Resume
- Pause button that halts the pipeline after the current step completes
- Resume button to continue from where it paused
- Paused state persists across page reloads
- Visual indicator showing pipeline is paused (not failed)
- Distinguish between "paused by user" and "waiting for approval gate"

### 6b.3: User Gating Controls (Mid-Run)
- Enable/disable gating from the pipeline screen at any time (not just at creation)
- Toggle individual gates on/off mid-run
- Gate approval inline on the pipeline screen (approve/reject buttons per gate)
- Show what the gate is waiting for (e.g., "Waiting for topic approval")
- Skip gate option for admin users

### 6b.4: Compact Pipeline Layout
- Redesign pipeline from single tall column to compact row-based layout
- Steps displayed as horizontal cards/chips in rows
- Each step shows: icon, name, status (pending/running/done/failed), duration
- Color-coded status (green=done, blue=running, gray=pending, red=failed)
- Scrollable if many steps, but most should be visible without scrolling
- Current step highlighted prominently

### 6b.5: Step Drill-Down
- Click on any completed step to see what the agent thought and created
- Show: agent name, input summary, output artifacts, duration, token usage
- Expandable "thinking" section showing the agent's reasoning
- Link to view the full artifact from within the step detail

### 6b.6: Live Agent Thinking
- Always show the active step's live thinking/streaming output
- Useful for debugging system prompts and understanding agent behavior
- Auto-scroll to bottom as new content arrives
- Collapsible panel so it doesn't dominate the screen
- Syntax highlighting for code blocks in agent output

### 6b.7: File Format Support (Input)
- Accept uploads of: PDF, DOC, DOCX, MD, TXT, RTF, HTML
- File upload button on the New Article form (seed sources, worldview files)
- Server-side text extraction for each format
- Uploaded files stored in project's inputs/ directory
- Display uploaded files as removable bubbles/pills in the form

### 6b.8: Form Enhancements
- Bubble/tag input component for seed sources, sensitive areas (reusable)
- Worldview lens dropdown: Neutral, Progressive, Conservative, Libertarian, Socialist, Environmentalist, Techno-optimist, Humanist, Custom + file upload
- Sensitive areas tag selector with pre-populated dropdown + custom entries
- Expanded audience options with custom entry persistence
- Expanded purpose options with "Convince of what?" follow-up field
- Source file upload button next to seed sources (PDF, DOC, DOCX, MD, TXT, RTF, HTML, URL lists)

### 6b.9: Article Management
- Delete button (trash icon) on article list items and article viewer
- DELETE /api/projects/:id endpoint
- Confirmation dialog before deletion
- Multiversion article regeneration (opens pre-filled form, creates v2/v3 in output/)
- Version selector tabs/dropdown in article viewer

---

## Phase 6c: Settings & Form UX Overhaul *(requested March 10)*

**Goal:** Make settings, article creation forms, and the overall editing experience dramatically more usable and customizable.

### 6c.1: Worldview & Analytical Engine Documents
- Viewable, editable worldview document in settings (with upload/create file capability)
- Viewable, editable analytical engine document in settings (with upload/create file capability)
- Ability to select standard or custom worldview and analytical engines (more/less strict or custom)
- Worldview extraction toggle should consider writing seed sample (not just topic context) and offer at seed entry point

### 6c.2: Writing Types & Form Customization
- Add missing writing types: Character Ladder, Character Reveal, long-form fiction styles, non-fiction article styles based on author analysis
- Expandable/collapsible Article form subsections to break down how forms work and allow customization
- Ability to tweak/customize structures within each form
- Drag-and-mix form components from multiple forms to create custom named forms
- Save custom forms with user-defined names

### 6c.3: Information & Explanation System
- Information icons (hover/click) for pop-up explanations on all confusing/specialist selections throughout UI
- More explanation for "Purposes" — text box for each purpose explaining what it does (not just "convince")
- Model assignments screen: add explanations of what each model does (expandable), spell out S1/S2/S3
- Auto seed research: clarify in UI it only applies to articles

### 6c.4: Drag-and-Drop File Handling
- Drag-and-drop file upload with highlighted area + plus button for adding files or text-to-file
- Same drag-and-drop capability for sources section
- File preview cards showing filename, line count, file type badge
- Text-to-File popup modal (inspired by Claude UI): title field, content textarea, creates named file

### 6c.5: Sources & Research
- Favorite sources: list existing favorites, ability to enter/save on settings screen
- Seed sources: domain entries should be understood as entire domain (not just landing page)
- Search boxes: ability to 'x' out individual entries instead of having to backspace

### 6c.6: LLM Chat & Agent Improvements
- LLM chat feature should not give stock reply — wire it up to actually work
- Writing profiles should be accessible from any screen (top-right dropdown?) not just dedicated tab

### 6c.7: Pipeline Human Controls
- User approval gates in pipeline (not just AI approval gates)
- Fine-grained edit control system: force/allow edits with granular choices (logical inconsistency, factual inaccuracy, structural weakness, stylistic weakness)
- Evaluation system for human edits/feedback

### 6c.8: Character Dossier Global Database
- Character dossiers saved globally in a searchable database (by name, topic, etc.)
- Not just per-article — characters persist across projects
- Character profiles viewable and editable from Characters DB tab

### 6c.9: Form UX Polish
- Form changes should prompt save if user leaves without saving (non-forceful prompt)
- Standardize dropdown/number selector widths (narrower, like save button)
- Bigger up/down arrows in number input boxes

---

## Phase 6d: Chat Layout Option *(requested March 10)*

**Goal:** Add a 4th view layout option for the main interface.

### Layout
- 4th view option where the chat is at bottom-center of the screen
- Rest of the right pane remains on the right side
- Only the chat shifts out from the right pane to bottom-center
- Toggle via existing view switcher icons in top-right

---

## Phase 6e: Signup Page Fixes ✅ *(Bug — requested March 10)*

**Goal:** Fix signup page UI/UX issues.

### Fixes Needed
- Remove username field entirely — email IS the username
- Show "Continue with Google" OAuth button prominently on signup page (currently missing)
- Fix confusing copy: "or sign up with email" doesn't make sense alongside the email field
- Clarify email verification flow in the UI
- Simplify to: Google OAuth button + email/password fields + submit

---

## Phase 6f: Pipeline Bugs & Quality *(reported March 11)*

**Goal:** Fix active pipeline bugs discovered during live testing.

### 6f.1: Stale Status Display Bug ✅
- ~~Pipeline is running but top-right still shows "STALLED 12/27"~~ ✅
- ~~Stale status detection not clearing properly when pipeline resumes~~ ✅
- Fix: improved detectRealStatus with manifest age check, stalled CSS styling, poll continues for stopping state

### 6f.2: Running Pipeline Not Showing in Sidebar ✅
- ~~Active pipeline not appearing under "Running" in the left pane~~ ✅
- ~~Sidebar should always show actively running pipelines~~ ✅
- Fix: stalled projects route to pipeline view, sidebar/home refresh after each poll

### 6f.3: Pipeline Stops When Navigating Away
- Pipeline stopped when user navigated to view another article and came back
- Pipeline should NOT stop just because user leaves the pipeline screen
- Pipeline should run independently of which page the user is viewing

### 6f.4: Step Loss on Stop/Resume ✅
- ~~If pipeline is stopped halfway through a step, the entire step is lost~~ ✅
- Fix: introduced "interrupted" status, preserved in manifest, reset to "pending" on resume

### 6f.5: Instant Green on Stop ✅
- ~~User clicked "Stop" and all steps immediately showed green~~ ✅
- Fix: UI immediately shows "stopping" state, marks running dots as stopped, 1500ms delay before re-poll

### 6f.6: Final Packaging Broken ✅
- ~~Final article still has weird numbers and section headers~~ ✅
- ~~References showing as V1, V2 etc.~~ ✅
- Fix: resolveSourceReferences() converts V-IDs to sequential footnotes, strips section card metadata

### 6f.7: Version Preservation on Reruns ✅
- ~~Reruns and regenerations should NOT overwrite earlier project files~~ ✅
- ~~Need to preserve earlier versions and allow browsing them~~ ✅
- ~~Each rerun creates a new version directory (v1/, v2/, v3/)~~ ✅
- Fix: /run endpoint archives output + manifest to versions/vN/ before resetting; versions list + read API endpoints added
- Remaining: Version history browser UI in article viewer

### 6f.8: Context Window Sandboxing (Critical)
- Confirm context windows match agent specs — what is the actual mechanism of giving the writer only the card in each turn?
- Agents should be sandboxed so they physically cannot access context they shouldn't see
- Don't rely on prompt instructions ("don't look at other context") — enforce at code level
- This relates to Phase 9 (Agent Context Sandboxing) but is more urgent than originally planned

---

## Phase 6g: House Style System *(requested March 11)*

**Goal:** Implement a configurable citation/style system for articles.

### Default House Style (Scribblios Default)
- Oxford Comma: OMIT (exception: genuine ambiguity)
- Em Dashes: spaces on both sides — like this
- Ellipses: spaces on either side ... like this
- Numbers: spell out 0-9, numerals for 10+ ("nine suspects" but "12 witnesses")
- Large numbers: numerals for millions/billions ("$5 million")
- Dates: Month Day, Year (March 7, 2026), no ordinal suffixes
- Block quotes: any quote >50 words becomes block quote
- Paragraph length: break every 3-5 sentences in long-form
- Subheadings: use H2/H3 liberally as signposts
- Titles: capitalize only before name, lowercase standalone
- Work titles: italics for books/movies/publications, quotes for articles/songs
- Digital platforms: proper nouns (Substack, Twitter, Google)
- Tone: authoritative but accessible, active voice, punchy transitions

### Style System Features
- Users can select default house style OR choose common alternatives: APA, Chicago, MLA, AP Style, etc.
- Style selection available in both Settings AND the article creation form
- Style rules injected into agent system prompts
- Style affects: citations, formatting, punctuation, numbers, capitalization
- Custom style creation option for power users

---

## Phase 7: AI Cowork Editing Mode

**Goal:** Full-pane AI chat interface for collaborative article editing, inspired by Claude Cowork.

### Standard Mode (3-pane)
- Middle pane becomes a full AI chat interface for discussing the article
- AI makes edits to the article based on conversation
- Edits appear as live artifacts in the right pane
- Chat context includes full article content, research notes, and source ledger

### Focus Mode (2-pane, triggered by clicking an artifact)
- Left sidebar disappears entirely
- AI chat occupies the left half of the screen
- Article (with AI edits applied) occupies the right half
- Real-time diff highlighting shows what the AI changed
- Accept/reject per-edit controls
- "Back to overview" button to return to 3-pane layout

### Technical
- WebSocket or SSE for streaming AI responses
- Operational transform or CRDT for conflict-free edits
- Edit history with undo/redo
- Article version snapshots before and after each editing session

---

## Phase 8: UX Improvements & File Handling

**Goal:** Smoother document workflows, smarter form autopopulation, and Claude-inspired file handling.

### Autopopulate Form Fields from Existing Materials
- Create or assign a new agent type (or repurpose chat agent) to analyze uploaded existing materials
- Agent reads uploaded content and auto-fills form fields: topic, audience, purpose, tone, length, key arguments, seed sources
- System prompt must deeply analyze the material — not just surface-level keyword extraction
- Pre-fills should be editable by user before submission

### Drag-and-Drop File Uploads (Claude-inspired)
- All document upload areas support drag-and-drop (article creation form, chat window, archive browser, worldview upload)
- Chat window accepts drag-and-drop files directly into the conversation
- Visual drop zones with dashed border + hover state
- **Text-to-File Popup Modal** (inspired by Claude UI):
  - Title field ("Name your content")
  - Content textarea ("Type or paste in content...")
  - Creates a named file in the system from pasted text
  - Cancel / Add Content buttons
- File preview cards showing filename, line count, file type badge

### Tab Crowding Fix
- Chrome-style tab compression with icons and tooltips when many tabs are open
- Show full tab names on hover
- Graceful handling of 10+ open tabs

### Chat Agent File Awareness
- Dragged files become part of chat context
- Agent can reference and quote from uploaded files
- File chips/badges in chat input showing attached files

---

## UI Polish Backlog *(Post-Phase 8)*

Discovered issues to be addressed after the core phases are complete.

### Toolbar & Navigation
- Toolbar icon positioning — collapse/expand icons should stay fixed relative to the right edge and move with the sidebar
- Dark mode toggle placement — should return to its original position on the left side of the toolbar
- Active article highlight — when opening an article, it should scroll to the top and become highlighted in the left sidebar article browser

### Article Viewer
- Compact action icons — Copy, Export, Regenerate, Delete buttons should be small icons instead of full buttons to avoid scrolling on smaller windows
- Word count / read time relocation — move these stats into a small row underneath the action icons, or into a text-editor-style status bar
- Responsive hamburger collapse — when the window gets too tight, action icons should collapse into a hamburger dropdown menu inside the article view

### Sources & Research Library
- Combine Sources + Favorite Sources into a single "Research Library" section in sidebar
- Make sources/arguments user-searchable (not just agent-accessible)
- Add-to-project workflow from home-level Sources screen with project picker
- Arguments (pro/con/neutral) searchable alongside sources with strength indicators

---

## Phase 9: Agent Context Sandboxing

**Goal:** Enforce CONTEXT LOAD/EXCLUDE specs at the code level, not just prompt instructions.

- Audit all 22 agent specs for CONTEXT LOAD and CONTEXT EXCLUDE declarations
- Update `context_builder.js` `fileMapForStep()` to cover ALL pipeline steps (currently missing editing passes)
- Fix `phase_handlers.js` structural editor — currently passes full draft despite spec saying "spine only"
- Add validation layer: before passing context to agent, verify it matches spec's allowed files
- Log context violations for debugging
- Unit tests for context isolation per agent

---

## Phase 9b: Worldview & Priors Interview System *(requested March 11)*

**Goal:** Design an optional, exhaustive in-depth worldview interview for new users (and existing users) that builds a comprehensive understanding of how they think, reason, argue, and write. This document feeds into the pipeline's voice, framing, and editorial agents.

> **NOTE:** When building this, do deep research on epistemology interviews, belief elicitation, cognitive style assessment, argumentation frameworks, and writing voice profiling.

### Interview Design
- Multi-session interview — most people won't finish in one sitting
- Every answer incrementally adds to their worldview/priors document
- Progress is saved; user can resume any time
- Conversational AI-driven interview (not just a form)
- Adaptive: follow-up questions based on previous answers

### Interview Domains (Non-Exhaustive — Needs Deep Research)
- **Epistemological stance:** How do you evaluate evidence? What counts as proof? Empiricist vs. rationalist vs. pragmatist tendencies
- **Political/ideological orientation:** Not just left/right — nuanced positions on governance, markets, social policy, individual vs. collective
- **Ethical framework:** Utilitarian, deontological, virtue ethics, care ethics, pragmatic — how do they weigh competing values?
- **Rhetorical style:** Do they prefer data-driven arguments, narrative persuasion, Socratic questioning, emotional appeals, authority citation?
- **Argumentation approach:** How do they handle disagreement? Steelman? Concede points? Contrarian instincts? How charitable to opposing views?
- **Knowledge domain confidence:** Where do they feel expert vs. novice? What topics do they defer to authority on?
- **Aesthetic/stylistic preferences:** Formal vs. casual? Dense vs. accessible? Literary vs. journalistic? Use of humor, irony, metaphor?
- **Audience assumptions:** Who do they write for? How much do they assume the reader knows? Do they write up, down, or laterally?
- **Truth and framing values:** How important is "objectivity"? Do they believe in neutral reporting? What role does framing play?
- **Intellectual influences:** Who do they read, admire, disagree with? What thinkers/writers shaped their worldview?
- **Hot-button topics:** Where are they most opinionated? Where are they most uncertain? What topics make them defensive?
- **Cultural context:** Background, lived experience, professional lens that shapes their perspective
- **Conviction spectrum:** What are they willing to argue strongly for? What are they open to changing their mind on?
- **Persuasion philosophy:** What makes a piece of writing "convincing" to them? What do they find manipulative vs. legitimate?

### Output: Worldview/Priors Document
- Structured JSON + human-readable markdown
- Feeds into: Mode B (worldview document), Frame Pass, Voice Pass, Contrarian Guard
- Versioned — evolves over time as user answers more questions or updates positions
- Exportable and editable by user
- Used by pipeline agents to calibrate tone, framing, argument structure, source weighting

### Technical
- Interview conducted via the LLM chat agent (once wired up)
- Questions generated dynamically by an Interview Agent with access to the worldview schema
- Partial completion stored in user profile
- Admin can view (but not edit) user worldview documents
- Integration with Phase C (Voice and Frame) pipeline agents

---

## Phase B: Editorial Quality *(Pipeline Enhancement)*

**Timeline Estimate:** 1-2 weeks.

The revision passes and Cold Read are the editorial backbone. This is where the system goes from "produces text" to "produces good text."

### What to Build
- Remaining revision passes: Structural, Reasoning (with extended thinking), Voice, Completeness, Coherence
- Cold Read Stages 2 (aspirational, extended thinking) and 3
- Cold Read synthesis + cut material preservation + series evaluation
- Change Log + diff tracking between passes
- Escalation handling with budgets
- Rollback mechanism (compare against earlier pass versions)
- Creative Editor agent (global assessment, not per-card)

### Tests
- **B1** — Pass Value Assessment: At least 3 of 6 passes make meaningful changes, post-pass Cold Read S1 ≥ 0.5 higher
- **B2** — Escalation Paths: Structural flaw detected and resolved without human intervention
- **B3** — Cold Read Aspirational: S2 suggestions are piece-specific, actionable, feasible
- **B4** — Creative Latitude: Human prefers version WITH creative insertions
- **B5** — Diff Tracking: Human can reconstruct editorial journey from diffs alone

---

## Phase C: Voice and Frame *(Pipeline Enhancement)*

**Timeline Estimate:** 1-2 weeks.

Voice/frame is the most nuanced part. The Evaluator and variant system are new infrastructure.

### What to Build
- Multi-stage Evaluator (3 stages, 1-6 calls)
- Mode B (worldview document)
- Phase 5b (Brief extraction)
- Phase 6b (Frame Pass with contrarian guard)
- Mode C (worldview + voice profile)
- Phase 6c (Voice Pass with contrarian guard)
- Preview mode (apply tone changes to one section first)
- Variant system (re-run different forms on same source material)
- Additional article forms: add Forms 1, 7, 8

### Tests
- **C1** — Evaluator with Complete Draft: recommendation matches human editor
- **C2** — Evaluator with Fragments: final piece contains material from ≥2 fragments, woven coherently
- **C3** — Frame Pass with Worldview: framing consistent with worldview, coherent to unfamiliar reader
- **C4** — Contrarian Guard: steelman section preserved at full strength
- **C5** — Variant System: both variants use same sources, genuinely different structures
- **C6** — Preview Mode: preview accurately represents full rewrite

---

## Phase D: Scale and Polish *(Pipeline Enhancement)*

**Timeline Estimate:** 2-3 weeks.

Parallelization and longform are the biggest engineering challenges.

### What to Build
- Parallelization (research parallel, then section-level passes)
- Researcher sub-agents
- Longform pipeline (parts, compression, cross-part passes)
- Remaining article forms (all 9)
- Cost tracking and circuit breakers
- Complexity profiles (light/standard/heavy/auto)
- Context budget enforcement (split calls exceeding max_tokens)
- Source ledger live updates (escalations trigger ledger updates)
- State regeneration after human edits

### Tests
- **D1** — Parallelization Integrity: parallel output equivalent to sequential
- **D2** — Longform Article: 10,000-word, 3-part piece with no visible part boundaries
- **D3** — Cost Circuit Breaker: system pauses at ceiling, does not exceed
- **D4** — Researcher Sub-Agents: sub-agent-sourced studies appear in source ledger

---

## Phase E: Book Mode *(Pipeline Enhancement)*

**Timeline Estimate:** 2-4 weeks.

Book mode is the most ambitious feature. Chapter-to-chapter coherence across 60,000 words is genuinely hard.

### What to Build
- Book-level planning (Book Plan, chapter outlines, act structure)
- Chapter-level pipeline with book context injection
- Cross-chapter passes (arc, thread, transitions, pacing, voice)
- Book-level Cold Read (hybrid mode: summary first, then flagged chapters)
- Sliding window compression for chapter summaries
- Book forms B1-B7 (structural archetypes)
- Book forms B8-B17 (writer-specific variants)
- Form fusion system

### Tests
- **E1** — Short Book: 3-chapter, 12,000-word book with accumulating argument and consistent voice
- **E2** — Chapter Summary Compression: Chapter 5 correctly references details from compressed Chapter 2
- **E3** — Form Fusion: hybrid form reads as coherent blend of two writer styles

---

## Phase F: Self-Improvement *(Pipeline Enhancement — Ongoing)*

The Learning Loop improves the system with every piece.

### What to Build
- Learning Loop with highest-tier model + extended thinking
- Quality dashboard across pieces (longitudinal metrics)
- Patch testing (Supervisor generates 3 scenarios before applying)
- Setting-specific failure detection (20+ failure modes catalogued)
- Adaptive config recommendations
- Split config into essential and advanced for user ergonomics

### Tests
- **F1** — Learning Loop Detects a Real Pattern: proposes specific, testable patch with correct root cause
- **F2** — Patch Safety: high-risk patch flagged for human review, side effect revealed in test scenario
- **F3** — Quality Dashboard: accurately reflects 5-piece quality trajectory
- **F4** — Supervisor Rewrite: user feedback triggers prompt rewrite, output measurably improves on next run
- **F5** — Rollback Safety: bad prompt rewrite auto-detected, system reverts to previous version without user intervention

---

## Phase F-HR: Supervisor / HR Agent & User Feedback System

**Goal:** Let users give natural-language feedback about agent behavior (e.g., "the writer is too verbose," "stop hedging so much," "the researcher keeps missing YouTube sources"). A Supervisor/HR agent evaluates the feedback and, when warranted, rewrites the system prompts of the relevant agents to change behavior. Every change is versioned with automatic rollback if quality degrades.

### F-HR.1: Feedback Interface
- Feedback button accessible from pipeline view, article viewer, and step drill-down
- Free-text feedback: user describes what went wrong or what they want different
- Optional: tag which agent(s) the feedback is about (auto-suggested from context)
- Feedback history log viewable in settings (what you said, what changed, when)

### F-HR.2: Supervisor/HR Agent
- Dedicated high-tier agent (extended thinking) that receives user feedback
- Analyzes feedback against: the agent's current system prompt, the agent's recent outputs, the user's voice/worldview profile
- Decides: Is a prompt rewrite warranted, or is this a one-off issue better handled by config/settings?
- If rewrite warranted: generates a targeted diff to the agent's system prompt
- If not warranted: explains to user why and suggests alternative (e.g., adjust voice sliders, change research depth)
- Never rewrites core safety constraints or structural pipeline logic — only behavioral/stylistic/quality directives

### F-HR.3: Prompt Versioning & Rollback
- Every agent system prompt is versioned (v1, v2, v3...) with timestamps and the feedback that triggered each change
- Before applying a rewrite, Supervisor runs a mini-evaluation: generate sample output with old prompt vs. new prompt on same input
- User can preview the proposed change before it takes effect (optional — can also auto-apply)
- Automatic quality monitoring after rewrite: if next N articles score lower on relevant metrics, auto-rollback to previous version
- Manual rollback: user can revert any agent to any previous prompt version from settings
- Diff view: show exactly what changed between prompt versions

### F-HR.4: Scope & Guardrails
- Users can influence: tone, verbosity, hedging behavior, source preferences, formatting choices, argumentation style, research depth priorities
- Users CANNOT influence: factual accuracy requirements, source verification standards, plagiarism guards, safety constraints, pipeline step ordering
- Rate limiting: prevent rapid-fire rewrites that destabilize the system (cooldown period between rewrites to same agent)
- Compound drift detection: if an agent's prompt has drifted significantly from its original baseline over many rewrites, flag for human review
- Admin override: admin can lock any agent's prompt to prevent user modifications

### F-HR.5: Multi-User Isolation
- Prompt rewrites are per-user — one user's feedback doesn't affect another user's agents
- Each user has their own prompt version history per agent
- Default prompts (baseline) are shared and maintained by the system
- User-modified prompts stored in user profile alongside voice/worldview data

### Tests
- **F-HR-T1** — Feedback Loop: user says "too verbose," Supervisor trims verbosity directive, next output is measurably shorter
- **F-HR-T2** — Guardrail Enforcement: user tries to disable source verification via feedback, Supervisor refuses and explains why
- **F-HR-T3** — Auto-Rollback: bad rewrite causes quality drop, system reverts within 2 articles
- **F-HR-T4** — Drift Detection: after 10+ cumulative rewrites, system flags agent for baseline review

---

## Phase F+: AI Image Generation

### F+1: Title & Hero Image Generation
- AI-generated title/hero images for each article
- Style options: photographic, illustration, abstract, editorial, minimalist
- Prompt derived from article topic, tone, and audience
- Multiple options generated, user selects or regenerates
- Integration with image generation APIs (DALL-E 3, Midjourney API, Stable Diffusion)

### F+2: Inline Article Images
- Context-aware image placement throughout the article body
- Images triggered by section content, not just title
- Support for: photographs, illustrations, diagrams, infographics
- Optional — user can toggle per-article or globally
- Smart placement: after key claims, at section transitions, near data points

### F+3: Cartoons & Editorial Art
- Magazine-quality editorial cartoons (with or without text/captions)
- Style matching to publication voice (satirical, informative, whimsical)
- Text overlays on images when appropriate
- Inspired by high-end magazine editorial art (New Yorker, Atlantic, etc.)

### F+4: Data Visualization
- Auto-generate graphs, charts, and tables from research data
- Chart types: bar, line, scatter, comparison tables, timelines
- Styled to match article theme and brand colors
- Interactive versions for web output, static for PDF/print
- Data sourced from source ledger findings and research notes

### F+5: Image Optionality & Control
- Per-article toggle: enable/disable images entirely
- Per-section control: which sections get images
- Image density setting: sparse, moderate, rich
- Style consistency across article (all images share visual language)
- Manual override: user can upload replacement images for any slot
- Image alt text auto-generated for accessibility

---

## Phase F++: Writing Style Packs & Voice System

### F++1: Viral Substack Style Pack
- Punchy, fast-paced writing with minimal paragraphing
- Short sentences, dramatic line breaks, conversational urgency
- Style characteristics: no formal paragraph structure, one-line punches, strategic bold/italic, rhetorical questions, direct reader address
- This is a preset/style pack (not slider-based) — a complete writing personality
- Challenge: making AI output convincingly human in this style
- A/B testing framework to measure which outputs read most naturally

### F++2: Style Packs System (General)
- Pre-built style packs beyond voice presets: Viral Substack, Long-Form Narrative, Academic Explainer, Op-Ed, Feature Magazine, Newsletter, Technical Deep-Dive
- Each pack defines: sentence length distribution, paragraph structure, rhetorical devices, pacing patterns, formatting conventions
- Style packs are distinct from voice — style is *how* you write, voice is *who* you sound like
- Users can combine a voice profile with any style pack
- Custom style pack creation from example articles

### F++3: Voice Subtypes
- Break each user's voice into distinct subtypes based on analysis
- Example subtypes: Twitter voice (punchy, hot-take), Substack voice (longer-form, analytical), Formal voice (professional, measured)
- Subtypes derived from user's actual writing samples across platforms
- Further tweaking and training using autoResearch (Karpathy method)
- Per-article subtype selection: "Write this in my Substack voice" vs "Write this in my Twitter voice"
- Subtype blending: mix percentages of different voice subtypes

### F++4: AutoResearch Voice Training (Karpathy Method)
- Integration with Karpathy's autoResearch methodology for voice model training
- Automated collection and analysis of user's public writing
- Iterative refinement: generate sample → compare to real writing → adjust → repeat
- Quantitative voice metrics: sentence length variance, vocabulary richness, rhetorical device frequency
- Voice model versioning (track improvements over time)

---

## Phase F+++: Knowledge Graph, Worldview KG & Advanced Memory

> **STATUS:** Full implementation spec written (SPEC_worldview_kg_style.md, March 12, 2026). Ready for Clawd pipeline implementation.

### F+++0: Worldview Knowledge Graph (WKG) *(NEW — Spec Complete)*

Two-layer dynamic worldview system replacing the static worldview document. Integrates with VoiceVault style emulator for context-aware voice retrieval.

#### Architecture: Hot Layer + Deep Layer
- **Hot Layer** (~500 tokens): Compact, always loaded into architect/writer context. Contains top 20 strongest positions with confidence scores. Regenerated every 5 articles from deep layer analysis
- **Deep Layer** (full graph): SQLite `worldview_kg.db` with positions, arguments, authorities, evidence, edges, topic index, Twitter signals, evolution log. Queried on-demand by topic during research and drafting
- **Retrieval**: Researcher agent queries deep layer by article topic → retrieves relevant positions, supporting arguments, trusted authority citations, and rhetorical exemplars → injects into architect context alongside hot layer

#### Trusted Authority Registry
- **Chris Masterjohn** — Biochemistry, nutrition, metabolic pathways (named source, high trust)
- **Pierre Kory** — Long COVID, minerals, micronutrient therapy (named source, high trust)
- **Midwestern Doctor / Forgotten Side of Medicine** — General health/disease background, historical medical context (ANONYMOUS — never named as source, use for background framing only)
- **Peter McCullough** — Mainstream-adjacent cardiology, COVID treatment protocols (named source, medium-high trust)
- **Justus R. Hope** — Mainstream-adjacent medicine, treatment access advocacy (named source, medium trust)
- Start-here-verify-always approach: authorities are starting points for researcher agent, never sole sources

#### Twitter Feed Integration
- Periodic batch ingestion of health-related Twitter interactions (likes, replies, quotes, bookmarks)
- Map interactions to WKG positions as strength/weakness signals
- Extract stance indicators: agreement, disagreement, nuance, sarcasm detection
- Feed into hot layer regeneration (interactions boost/demote position confidence)

#### Rhetorical Function Tagging (VoiceVault Extension)
- Tag VoiceVault chunks by argumentative role: steelman, mechanism_explain, counterintuitive_intro, authority_cite, concession_pivot, data_interpret, narrative_hook, removal_before_addition
- Context-aware exemplar retrieval: when writing a steelman section, retrieve steelman exemplars from user's archive
- Integration with voice budget system (1500 token hard cap)

#### Pipeline Integration Points
- **Research phase**: Deep layer queried for relevant positions + trusted authority citations → injected into researcher context
- **Architect phase**: Hot layer always loaded + topic-specific deep layer results → shapes article structure and framing
- **Drafting phase**: Rhetorical exemplars retrieved per section card type → voice-matched writing
- **Frame pass**: WKG positions inform contrarian guard — knows which positions user holds strongly vs. tentatively
- **Learning loop**: Post-publish analysis updates position confidence scores and evolution log

#### Implementation Plan (7 Phases via Clawd Pipeline)
1. Schema + storage layer (worldview_kg.db, migrations)
2. Ingestion pipeline (archive scan, Twitter batch, authority registry)
3. Hot layer generator (position ranking, compression, regeneration trigger)
4. Retrieval API (topic search, authority lookup, exemplar matching)
5. Pipeline wiring (researcher, architect, writer, frame pass integration)
6. Learning loop (post-publish updates, confidence drift, evolution tracking)
7. Testing + evaluation (A/B comparison vs. static worldview, quality metrics)

### F+++1: Knowledge Graph
- Persistent knowledge graph across all articles and research
- Entities: people, organizations, studies, claims, counter-claims, data points
- Relationships: supports, contradicts, cites, authored-by, affiliated-with
- Visual explorer: interactive graph visualization in UI
- Cross-article connections: surface links between research across different articles
- Query interface: "Show me all studies contradicting claim X"

### F+++2: Advanced Memory (LanceDB Pro / Vector Store)
- LanceDB Pro (or equivalent) for persistent semantic memory
- Store and retrieve: research findings, user preferences, writing patterns, source quality assessments
- Semantic search across all past research and articles
- Long-term context: agent remembers what was researched before, avoids redundant work
- Cross-project memory: insights from Article A available when writing Article B
- Memory decay: older findings weighted less unless explicitly pinned
- Privacy-aware: all memory local to user, never shared across accounts

### F+++3: Memory-Enhanced Pipeline
- Agents query memory store before starting new research
- "Have we researched this source before? What did we find?"
- Cumulative source reputation: sources that proved reliable across articles get higher trust
- Writing improvement memory: track which editorial suggestions improved articles over time
- Pattern detection: "Your last 5 articles all had weak conclusions — here's a specific intervention"

---

## Phase G: Multi-Project & Advanced Features

### G1: Multi-Project Architecture
- Multiple independent content projects per user
- Project switching, project-level config overrides
- Project templates (health science, tech, general)

### G2: Research Agent — Email Interviews
- Agent composes interview request emails to researchers/experts
- Tracks responses, integrates quotes into source ledger
- Drafts follow-up questions based on initial responses

### G3: Trend Analysis System
- Monitor PubMed/preprint servers for emerging topics
- Track trending discussions on Substack/Twitter in the health space
- Alert user to high-potential topics with supporting data
- Intake modes: Manual (user provides topic), Automated (trend module selects), Hybrid (trend suggests, user chooses)

### G4: Publishing Pipeline
- Publish to Substack (API integration)
- Publish to Twitter/X (thread format, API integration)
- Export to WordPress, Medium
- PDF export with formatting
- Schedule posts, cross-platform coordination
- Email newsletter integration

### G5: Monitoring & Feedback Loops
- Track article performance (views, shares, engagement)
- Feed engagement data back into Learning Loop
- Identify which topics/framings/voices perform best
- Auto-adjust recommendations based on publishing history

### G6: Competitor Analysis
- Track competitor content output, positioning, audience engagement
- Identify content gaps and opportunities
- Alert on trending topics competitors are covering

---

## Phase H: Full UI Overhaul

### H1: Consolidate into Single App
- Merge all UI components into one Next.js 14 + TypeScript + Tailwind app
- Unified navigation, auth, routing

### H2: Substack-Quality Rich Text Editor
- TipTap/ProseMirror-based editor
- Markdown import/export
- Inline media embeds (images, videos, tweets)
- Section-level editing with drag-and-drop reorder
- Real-time autosave
- Side-by-side source panel (show cited studies while editing)

### H3: Pipeline Dashboard
- Visual Kanban board for content stages
- Real-time WebSocket updates
- Stage-level progress indicators
- One-click approve/reject at gates

### H4: Research & Intelligence Views
- Source credibility cards with visual scores
- Knowledge graph explorer
- Trend analysis visualization
- Claim verification inline markers

### H5: Apple-Quality Design System
- Clean typography, whitespace, subtle animations
- Responsive layout (tablet support)
- Keyboard shortcuts
- Toast notifications

### H6: Settings & Configuration GUI
- All pipeline features configurable from GUI settings
- Tone slider visual controls
- Model selection, cost limits
- Research depth settings
- Publishing integrations setup

---

## Phase I: Guided Onboarding & VIP System

### I1: Guided Onboarding
- Guided intake flow for new users
- Import prior writing archives (Substack, blog)
- Import Twitter archives for voice training
- Guided API key setup flows

### I2: API Setup Automation
- Agent takes info from one screen, handles API setup behind the scenes
- OpenRouter, PubMed, Semantic Scholar, etc.

### I3: VIP User Accounts
- Special tier for family and friends
- Access to shared API keys (shared cost)
- Configurable per-VIP permissions

### I4: Admin Dashboard (Extended)
- Global usage metrics, cost tracking
- System health monitoring
- Feature flags, global config overrides
- All pipeline features accessible and configurable

---

## Phase J: SaaS Productization *(Future)*

- Subscription billing (Stripe integration)
- Usage-based pricing tiers
- Team/organization accounts
- White-label options
- API access for developers
- Custom domain support

---

## Technical Debt & Infrastructure

- ~~HTTPS/TLS setup (nginx reverse proxy + Let's Encrypt)~~ ✅ — Let's Encrypt cert active, nginx reverse proxy live, auto-renewal configured
- ~~Privacy Policy page at /privacy~~ ✅ — Branded page with Scribblios styling deployed March 11
- ~~Terms of Service page at /tos~~ ✅ — Branded page with Scribblios styling deployed March 11
- ~~Server restart resilience~~ ✅ (systemd user service with Restart=always)
- Automated backups for project data
- Error logging and monitoring
- Rate limiting on API endpoints
- Input sanitization audit
- Accessibility (WCAG 2.1 AA) pass on all UI components
- MX records for scribblios.com (if sending email from @scribblios.com)

---

## Article Versioning System

- Regenerate articles with modified settings
- Version history with diff view
- Side-by-side version comparison
- Character Ladder view (hierarchy/development)
- Character Reveal view (introduction strategy)
- Dossier management
- Analytical Engine view (processing steps and results)

---

## Priority Order Summary

| # | Phase | Status | Dependencies |
|---|-------|--------|-------------|
| 1 | Single-User Login | **✅ Complete** | None |
| 2 | Multi-User Support | **✅ Complete** | Phase 1 |
| 3a | Google OAuth | **✅ Complete** | Phase 2 |
| 3a | Email Verification | **Blocked** (needs SMTP creds) | Phase 2 |
| 3b | Engine Reliability & Bug Fixes | **In Progress** | Phase 2 |
| 4 | Public Landing Page + Subpages | **Partially Complete** | Phase 3 |
| 5 | Dashboard Title Update | **✅ Complete** | Concurrent |
| 6 | Research Pipeline Optimization | **HIGH PRIORITY** | Phase 3b |
| 6b | Pipeline UX Overhaul | **🔴 #1 PRIORITY** | Phase 3b |
| 6c | Settings & Form UX Overhaul | **HIGH PRIORITY** | Phase 3b |
| 6d | Chat Layout (4th View) | Planned | Phase 6b |
| 6e | Signup Page Fixes | **✅ Complete** | Phase 3a |
| 6f | Pipeline Bugs & Quality | **🔴 CRITICAL BUGS** | Phase A |
| 6g | House Style System | **HIGH PRIORITY** | Phase 6b |
| 7 | AI Cowork Editing Mode | Planned | Phase 6b |
| 8 | UX Improvements & File Handling | Planned | Phase 7 |
| — | UI Polish Backlog | Deferred | Post-Phase 8 |
| 9 | Agent Context Sandboxing | Deferred | Independent |
| 9b | Worldview & Priors Interview | Planned (needs deep research) | Phase 6c, Phase C |
| B | Editorial Quality (Pipeline) | Planned | Phase A complete |
| C | Voice and Frame (Pipeline) | Planned | Phase B |
| D | Scale and Polish (Pipeline) | Planned | Phase C |
| E | Book Mode (Pipeline) | Planned | Phase D |
| F | Self-Improvement (Pipeline) | Ongoing | Phase B+ |
| F-HR | Supervisor/HR Agent & User Feedback | Planned | Phase F |
| F+ | AI Image Generation | Planned | Phase D+ |
| F++ | Writing Style Packs & Voice Subtypes | Planned | Phase C |
| F+++ | Knowledge Graph, WKG & Advanced Memory | **Spec Complete** (WKG) | Phase B+ |
| G | Multi-Project & Advanced | Future | Phases 1-8 |
| H | Full UI Overhaul | Future | Phase G |
| I | Guided Onboarding & VIP | Future | Phase H |
| J | SaaS Productization | Future | Phase I |

---

## Ship Order

**What to ship first (in order):**

1. ~~**Landing page**~~ ✅ (hero + features done, subpages pending)
2. ~~**Multi-user support working**~~ ✅
3. **Email confirmation working** — Needs SMTP credentials (Gmail App Password or AWS SES)
4. ~~**Google OAuth working**~~ ✅ (pending: publish consent screen in GCP)
5. **Engine works without bugs** — Continue testing pipeline quality, stop/resume, regenerate
6. **🔴 Pipeline UX Overhaul (Phase 6b)** — Live artifacts, pause/resume, gating, compact layout, step drill-down, live thinking, file uploads
7. **Research optimization** — Rethink research methodology per intensity and article type
8. **Style Packs & Voice Subtypes (Phase F++)** — Viral Substack style, voice subtypes, autoResearch training
9. **Knowledge Graph & Memory (Phase F+++)** — LanceDB Pro, semantic memory, cross-project intelligence
10. **AI Image Generation (Phase F+)** — Title images, inline article images, cartoons, data viz
11. **Then:** AI Cowork editing, remaining UX improvements

---

## Pipeline Timeline Estimates

- **Phase A (MVP Pipeline):** ✅ Complete
- **Phase B (Editorial Quality):** 1-2 weeks
- **Phase C (Voice & Frame):** 1-2 weeks
- **Phase D (Scale & Polish):** 2-3 weeks
- **Phase E (Book Mode):** 2-4 weeks
- **Phase F (Self-Improvement):** Ongoing

**Total estimate for working v1 through Phase C:** 4-6 weeks from Phase A.
**Through Phase E:** 8-12 weeks from Phase A.
**Phase F:** Never ends.

The system is USEFUL from Phase A onward. Everything after makes it better.

---

## Architecture Quick Reference

| Component | Detail |
|-----------|--------|
| Server | Node.js + Express, port 3100 |
| Auth | express-session + session-file-store, Passport.js (local + Google OAuth) |
| Password | bcrypt |
| Data | Per-user directories: `runs_v2/{username}/` |
| Service | systemd user service: `clawcodex-gui.service` |
| VPS | Hetzner ubuntu-8gb-hel1-1, Tailscale 100.111.173.22 |
| Domain | scribblios.com → A record 46.62.199.249 (GoDaddy) |
| GCP | Project "Acanjl Clawbot" (mygotodoc.com account) |
| Brand | Sage #6B8F71, Tan #C9A96E, Cream #FDFBF7, Inter + Newsreader |
| Engine config | /home/claw/clawcodex/skills/newsroom/content_v2/config.yaml |

### Key Files
- Server: `/home/claw/clawcodex/skills/newsroom/gui/server.js`
- Frontend JS: `/home/claw/clawcodex/skills/newsroom/gui/public/app.js`
- HTML: `/home/claw/clawcodex/skills/newsroom/gui/public/index.html`
- CSS: `/home/claw/clawcodex/skills/newsroom/gui/public/style.css`
- Landing: `/home/claw/clawcodex/skills/newsroom/gui/public/landing/`
- Env: `/home/claw/clawcodex/skills/newsroom/gui/.env`
- Service: `~/.config/systemd/user/clawcodex-gui.service`

### Related Google Docs
- Content Engine GUI (Phases A-D): `1T6A_TsKgeGmu2YvFuawMUh_Bq_4t0l64PkAdMSBxq7k`
- Newsroom skill contract: `1fmWa-SLa1fB9zmyPOkpTrkc9v70p-Bn85EZTdLyFvJQ`
- Voice copying for users: `1ilSHztfRcLy0M2GvFeiRSFfkXlNfEiSlWvYT0YYwBwk`
- Credibility COI scoring: `1Am7h4zH_B_4DNmOinrSLPEbyFnb29y2YUhG6ODMQh98`
- ADD writing emulator: `15nuHInpkde7X0oodwTkHk8JjriMyPjeXiBR8QeXxhjM`
- Semantic Scholar: `1dIgBrdXvTk8ATT67suLg-bXa05W1dklqfB7dWO798pA`
- DevOps and meta learning: `1S13gJeottCDE6m5A-Ud0-DSpE2ocr1aQHoHPsJZidEs`
- OPENCLAW Memory Architecture: `1_oE3Tq4KG28cMOnzePAPkdWc5lIDisiJcs8eTSIpxTo`
- OPENCLAW Upgrade Outline: `1bFC_T-qxYzN7PTFX1GlzoAEMpmrBItMoXlS3yCTjdeg`
