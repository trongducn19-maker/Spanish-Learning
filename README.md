# Cuaderno: a personal Spanish A1.1 learning platform

A local learning app. Upload your class materials, review what was pulled out of them, and practise with quizzes built from your own vocabulary, verbs, sentences and grammar. Spaced repetition decides what comes back for review.

**Everything runs on this computer.** It uses no AI services, no API keys and no telemetry, and your files never leave the machine. All text analysis is rule-based: tables, `word = meaning` lines, headings, sentence patterns and a stored conjugation engine. Anything ambiguous is marked *needs review*. Nothing is invented.

## Start

Double-click **`start.bat`**, or run:

```powershell
.\start.bat
```

Then open **http://127.0.0.1:8000**. The server listens on localhost only. Close the window to stop it.

The first start creates `.venv` (Python 3.11+, preferably 3.13), installs the Python packages and builds the interface (Node.js 18+ is needed for that one build). Later starts take a few seconds.

## What it does

| Page | Purpose |
|---|---|
| Dashboard | Today's new words, due reviews, suggested quizzes, recent mistakes, streak and study time |
| My Materials | Upload PDF, DOCX, PPTX, XLSX, CSV, TXT, MD, HTML, JPG/PNG/WEBP or ZIP (folder structure kept). Shows an analysis report for each file, with review actions: accept, edit, reject, merge |
| Vocabulary | Card or table view, filters, word detail with conjugation table, sources, examples. CSV import/export, duplicate finder and merge |
| Grammar | The 23 seeded A1.1 concepts plus concepts found in your materials. Personal notes, focused practice |
| Quiz Center | Modes A–E: material only, cumulative, revision, random, focused. 28 question types, multiple choice and typed |
| Revision | Due items, recent mistakes, low-accuracy items, weak topics |
| Notes | Markdown notes with folders and tags, linked to words, grammar and materials |
| Progress | Charts and tables built from your real answers. JSON/CSV exports |
| Settings | Level, translation language, daily targets, quiz mix, accent strictness, review intervals, theme, OCR status, backups |

### Quiz behaviour
- One question at a time. Press `1`–`4` to choose an option and `Enter` to continue. Typed answers have accent buttons (á é í ó ú ñ ü ¿ ¡).
- Sentence questions show the English translation (can be turned off in Settings). Feedback shows the full sentence, an explanation and where the item came from.
- Accent checking: *lenient* accepts a missing accent with a warning, unless the accent changes the word (`el`/`él`, `si`/`sí`). *Strict* rejects it.
- Spaced repetition: a correct answer moves an item up the ladder (1, 2, 4, 7, 14, 30, 60, 120 days). A wrong answer moves it back two steps and makes it due immediately. Revision quizzes always include recent mistakes and due items.
- Questions answered in the last 3 days are avoided when possible, and a quiz never repeats a question.

### Review statuses
- **verified**: an explicit, consistent pair such as `la cocina = kitchen`, or anything you accepted.
- **needs review**: no article or word type, contradictory gender, an unknown grammar section (stored word for word), or a new verb whose conjugation is assumed to be regular. Not used in quizzes unless you allow it for a material-only quiz.
- **rejected**: hidden from quizzes and kept so it is not re-imported.

Re-processing or deleting a material never removes what you verified or edited.

## Data, backups and updates

| What | Where |
|---|---|
| Database | `data/database/spanish.db` (SQLite) |
| Uploaded files | `data/uploads/` |
| Backups | `data/backups/` |

- **Settings → Backups** creates a full backup (database and files) or a database-only backup as a ZIP file, which you can download or restore. Before a restore, a safety backup of the current state is made automatically. Restores reject archives with unsafe paths.
- **Updating the app** never deletes learning data. New tables are created automatically, and any schema change copies the database to `data/backups/pre_migration_*.db` first. The curriculum seed runs once and is versioned, so it does not overwrite your edits.
- To move to another computer, copy the `data` folder (or restore a full backup there).

## OCR for images and scanned PDFs (optional)
Text in images needs **Tesseract**, which runs locally. Install the Windows build from https://github.com/UB-Mannheim/tesseract/wiki, tick *Spanish* in the additional language data during setup, then restart the app. Without it, images are still stored and marked *OCR needed*. Press **Reprocess** after installing. Settings shows whether OCR was detected.

## Security
- The server only listens on 127.0.0.1. There is no external analytics and no outgoing network traffic.
- Uploads are limited to 100 MB, filenames are sanitised (including Windows reserved names), and all file access is confined to `data/`.
- ZIP files: absolute paths, `..`, drive letters, symlinks and encrypted entries are refused. Nested archives are not extracted. Member count, total size, member size and compression ratio are all limited. Uploaded files are never executed.

## Development

```powershell
cd backend; ..\.venv\Scripts\python -m pytest tests -q
```

```powershell
cd frontend; npm test; npm run build
```

For a hot-reloading UI, run `npm run dev` in `frontend` (port 5173, proxies `/api` to the backend on 8000) while the backend runs.

Structure: `backend/app/{api,services,models,database,seed}` (FastAPI, SQLAlchemy, SQLite). The services are `document_parser`, `material_analyzer`, `vocabulary_engine`, `conjugation_engine`, `quiz_engine`, `review_engine`, `backup_service` and `file_safety`. The interface is in `frontend/src/{pages,components,hooks,services,stores,lib}` (React, TypeScript, Vite, Tailwind, Recharts).

## Notes on the curriculum
- *mostrar* (o→ue) and *empezar* (e→ie) are stem-changing verbs. *correr* is a regular -ER verb. The seed lists them correctly.
- Gender and plural rules are suggestions with stated exceptions (el problema, la mano, el día). Words imported from materials keep the article the material gives.

## Known limitations
- Extraction relies on layout cues (tables, `=`/`:`/`–` separators, brackets, headings). Free-flowing prose produces fewer items, and those are marked for review.
- The conjugation engine covers the present tense only (regular, stem-changing, stored irregular and reflexive verbs). A new verb found in a material is assumed regular until you confirm or correct its forms.
- Handwritten or low-quality scans give poor OCR results, even with Tesseract installed.
