Below is a high-level product + design document for your Flutter app. Clean, minimal, and implementation-ready (no code).

---

# App Concept Document — “KeyStream Reader” (Working Title)

## 1) Overview (What the app is)

**KeyStream Reader** is a minimal reading assistant that converts long text (book pages, articles, notes) into a **word-by-word stream of only the most meaningful words**.

Instead of showing every word like normal speed-reading, it shows **keywords and keyphrases in the correct order**, so the user can quickly understand:

* what the text is about
* the main ideas
* the storyline / argument flow

The experience feels like a “compressed reading mode”.

---

## 2) Problem Statement

Most people don’t read long content because:

* it takes time
* it feels heavy
* they lose focus quickly
* they only want the main point, not every detail

Traditional summaries are helpful, but they:

* remove the “flow”
* feel too generic
* don’t let users skim at their own speed

---

## 3) Solution

KeyStream Reader gives a new format:

* **One keyword at a time**
* **Speed-controlled**
* **Ordered by original meaning**
* **Optional context view** for any word/phrase

It is designed for:

* fast understanding
* focus
* minimal cognitive load

---

## 4) Target Users

### Primary

* Students (quickly grasp chapters/notes)
* Busy readers (articles, blogs, research)
* People with low attention span / distractions
* People who want a “preview” before reading fully

### Secondary

* Professionals reading documentation
* Content creators extracting key ideas
* Language learners (keyword-based comprehension)

---

## 5) Core Use Cases (How it will be used)

### Use Case A — Article Understanding

1. User pastes an article
2. App generates key stream
3. User watches the stream for 30–90 seconds
4. User gets the “gist” instantly

### Use Case B — Study Mode

1. User uploads notes or chapter text
2. App streams important terms + concepts
3. User taps unfamiliar words to see context
4. User saves the session for revision later

### Use Case C — Pre-Reading Filter

1. User streams the keywords
2. Decides whether the full text is worth reading
3. Opens “Full Text View” if needed

---

## 6) Key Features (MVP)

### Input

* Paste text
* Import text file (optional)
* Share-to-app from browser (optional later)

### Processing

* Extract important words + keyphrases
* Preserve order and meaning flow
* Remove filler words (the, is, and, etc.)
* Generate stream output

### Playback

* 1 word at a time (default)
* Support 2–3 words mode (optional)
* Speed control (WPM slider)
* Play / Pause
* Back / Forward (skip controls)

### Context & Understanding

* Tap any streamed word → show:

  * the original sentence
  * optional short explanation (later feature)

### Saving

* Save session history
* Rename session (example: “DBMS Unit 2”)

---

## 7) Non-Goals (to keep it minimal)

* No heavy social features
* No complicated formatting editor
* No full PDF layout reader in MVP
* No “too many buttons” UI

---

# 8) Architecture (High-Level)

## Recommended Architecture Pattern

**Clean Architecture + MVVM**

* Clean separation between UI, business logic, and data
* Easy to scale later (offline, AI, sync, accounts)

### Layers

#### Presentation Layer (Flutter UI)

* Screens, widgets, animations
* ViewModels / State management
* Handles user interaction + playback state

#### Domain Layer (App Logic)

* “Generate Key Stream”
* “Control Playback”
* “Save/Load Sessions”
* Pure logic, testable

#### Data Layer

* Local storage (sessions, settings)
* Remote processing (optional AI extraction)
* Repository pattern to switch between local/remote easily

---

## Data Flow (Simple)

**User Input → Processing → Stream Output → Playback UI**

### Processing Modes (choose 1 for MVP, keep others as future)

1. **On-device extraction**

   * Fast, offline-friendly
   * Slightly less “smart”

2. **Cloud AI extraction**

   * Best results
   * Requires internet + cost control

**Best approach:**
Start with on-device extraction for MVP, then add AI mode as “Pro / Smart Mode”.

---

## Storage

Local-only (minimal):

* Saved sessions
* Last used speed
* Theme settings (light/dark)

Optional later:

* Cloud sync login

---

# 9) Screen List + Purpose (Minimal App)

## Screen 1 — Home / Library

**Purpose:** Entry point + saved sessions list

### UI Layout

* Top App Bar:

  * App name (KeyStream)
  * Search icon (optional)
  * Settings icon
* Main area:

  * List of saved sessions (title + date + length)
* Floating Action Button (FAB):

  * “New” (+)

### Minimal feel

* White space
* Simple list cards
* No clutter

---

## Screen 2 — New Session (Input)

**Purpose:** Add text and generate stream

### Sections

* Title field (optional)
* Large text input box:

  * placeholder: “Paste your article or notes here…”
* Buttons:

  * Primary: **Generate Key Stream**
  * Secondary: “Clear”
* Optional small options row:

  * Stream density: Low / Medium / High
  * Mode: Normal / Smart (if AI enabled)

### UX rule

Keep this screen extremely clean:

* 1 main action: Generate

---

## Screen 3 — Processing / Loading

**Purpose:** Provide feedback while generating

### UI

* Center loader
* Text: “Extracting key ideas…”
* Small tip line (optional): “This usually takes 3–10 seconds”

### Minimal

No progress bars unless needed.

---

## Screen 4 — Player (Main Experience)

**Purpose:** Word-by-word keyword stream playback

### Layout (Minimal, focused)

**Top**

* Back arrow
* Session title
* More menu (3 dots)

**Center**

* Main keyword display (big, bold, centered)
* Optional sub-line:

  * small “keyword type” indicator: concept / name / action (optional later)

**Bottom Controls**

* Play/Pause (center)
* Back 5 words / Forward 5 words (left/right)
* Speed slider (WPM)
* Density toggle (Low/Med/High) as a small button

### Important UI detail

The main word display must feel premium:

* Big typography
* Smooth fade/slide transition
* No distractions

---

## Screen 5 — Context / Detail (Modal / Bottom Sheet)

**Purpose:** Explain where the keyword came from

### Trigger

User taps the word during playback

### Content

* Keyword at top
* Original sentence highlight
* Optional:

  * “Why it matters” one-liner (later feature)
  * “Explain” button (later AI)

### Minimal UI

Bottom sheet is best:

* Doesn’t break playback experience
* Easy close gesture

---

## Screen 6 — Full Text View (Optional MVP)

**Purpose:** Let user see the original text quickly

### UI

* Simple scrollable text
* Highlight currently playing keyword (optional later)
* Jump-to keyword option (optional)

If you want strict minimal MVP, you can skip this screen.

---

## Screen 7 — Settings

**Purpose:** Small controls only

### Settings list

* Default WPM
* Default stream density
* Theme: Light / Dark / System
* Smart Mode (if AI enabled): On/Off
* Clear all sessions

Keep it short.

---

# 10) UI Design System (Clean + Minimal)

## Visual Style

* Neutral background (light gray/white)
* Black text with subtle secondary gray
* Single accent color (one brand color only)
* Rounded corners (not too bubbly)
* Very soft shadows or no shadows

## Typography

* Player word: very large (headline style)
* Controls: small, simple
* Titles: medium weight

## Spacing

* Generous padding everywhere
* Avoid dense layouts
* Use consistent spacing rhythm

## Motion

* Word transition animation:

  * Fade + slight upward movement
* Button feedback:

  * subtle scale/tap ripple
* No flashy animations

---

# 11) Playback UX Rules (Important)

* Playback should feel instant and smooth
* Allow “hold to fast-forward” (optional later)
* If user changes speed, apply immediately
* If user taps a word, pause playback automatically (optional)

---

# 12) Content Quality Rules (What makes it good)

The stream must not feel random.

Your extraction should prioritize:

* named entities (people, places, products)
* concepts (e.g., “database normalization”)
* actions (e.g., “increased”, “caused”, “reduced”)
* numbers and key stats (if present)

Avoid:

* filler words
* repeated words too often
* broken fragments with no meaning

---

# 13) Success Metrics (How you know it works)

* User understands the topic in under 60–90 seconds
* Playback feels addictive, not annoying
* Users save sessions for revision
* Low drop-off after “Generate”

---

# 14) Future Enhancements (After MVP)

* AI “Explain this keyword” feature
* Auto-generated 5-line summary
* Quiz mode from extracted keywords
* PDF import + OCR (advanced)
* Multi-language support
* Sync across devices
* “Study packs” (group sessions by folder)

---

# Final MVP Recommendation (Best Minimal Version)

If you want the cleanest first release:

### MVP Screens

1. Home (Saved sessions)
2. New Session (Paste text)
3. Player (Keyword stream)
4. Context (Bottom sheet)
5. Settings