# KeyStream

KeyStream is an AI‑powered RSVP speed‑reading app that summarizes long text and streams it word‑by‑word for rapid comprehension. It supports pasted text, document uploads, and URL imports, then turns the cleaned content into a focused reading session you can play, pause, and resume.

## What it does

- Summarizes long text using Groq LLaMA to reduce noise while preserving key ideas.
- Streams words in RSVP mode with intelligent pacing for long words and punctuation.
- Imports content from:
  - Pasted text
  - PDF/DOC/DOCX/TXT/MD files
  - Web URLs (Firecrawl extraction + markdown cleanup)
- Saves sessions locally with a rich library:
  - Search across titles and content
  - Sort by newest, recent, or length
  - Folders and tags
  - Recently read list
- Reader tools:
  - Bookmarks and highlights per session
  - Notes per session
  - Export summary + notes (clipboard)
- Immersive haptics tuned for reading and navigation

## How it works

1) **Ingest**
	- Text is pasted, uploaded, shared, or fetched from a URL.
2) **Extract & Clean**
	- Firecrawl retrieves the main content for URLs and a cleanup pass removes navigation noise.
3) **Summarize**
	- Groq LLaMA produces a structured summary for long content.
4) **Read**
	- The RSVP player streams words with configurable speed and layout.
5) **Organize**
	- Sessions, bookmarks, highlights, and notes are stored locally using Hive.

## Tech stack

- **Flutter** (UI)
- **Provider** (state management)
- **Hive** (local storage)
- **Groq API** (summarization via LLaMA)
- **Firecrawl API** (URL extraction)
- **flutter_vibrate** (haptics)
- **share_handler** (receive shared text/files)
- **file_picker + syncfusion_flutter_pdf + docx_to_text** (file parsing)

## Setup

1) Add API keys to secrets.json (root):
	- GROQ_API_KEY
	- FIRECRAWL_API_KEY
2) Run flutter pub get
3) Run the app

## Notes

- Keys are loaded from secrets.json at runtime.
- Local data is stored in Hive and will be migrated on first run.

---