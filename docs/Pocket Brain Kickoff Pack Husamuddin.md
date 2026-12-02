# Pocket Brain Kickoff Pack: Husamuddin (backend, mobile, testing)

Your own SRS (SRS 1 of 3) and the shared Development Plan stay the source documents. This pack turns them into a repo setup, one `AGENTS.md` file and eight prompts you paste into an AI coding agent (Codex, OpenCode, Claude Code, Antigravity or similar), one at a time.

## 1. Set up the repo (10 minutes)

1. Create one **private** Git repo `pocket-brain` with folders `contract`, `hub`, `mobile`, `web`, `golden`, `design`, `docs`.
2. Copy the two Stitch folders (`stitch_pocket_brain_mobile_ui`, `stitch_pocket_brain_web_ui`) into `design`. Agents can read each `screen.png`, `code.html` and `DESIGN.md`.
3. Export these documents as Markdown into `docs`: SRS 1 of 3 (yours) and the Development Plan. Sadik gets SRS 2 of 3 and the same plan.
4. Put the text from section 2 in `AGENTS.md` at the repo root. Codex and OpenCode read `AGENTS.md`; Claude Code reads `CLAUDE.md`, so keep a copy with that name. Check which rules file Antigravity reads and copy it there too.
5. Open the agent at the repo root and paste the prompts in section 3 in order. After each one: run the tests, read the diff, commit. Only then paste the next.

**Working tips:** one prompt, one deliverable. Start a new agent session for each prompt; `AGENTS.md` and the documents give the context. Review every change to `/contract` yourself, because Sadik depends on it. When the agent asks a question, answer it instead of letting it guess.

## 2. AGENTS.md (paste as is)

```
# Pocket Brain: agent instructions (Husamuddin's track)

Product: offline-first Android "second brain" built in Flutter. A photo, voice note or text becomes a structured entry (todo, idea, schedule, tablet, khata, math, place, thing). OCR, routing, validation and reminders run on the phone. Changes sync either to a laptop hub (FastAPI) or to Supabase. A React web dashboard (built by Sadik) shows them. Demo phone: Samsung Galaxy M15. Finals: 11 and 12 December 2026.

Read first: docs/Development Plan.md (contract = section 3, Supabase = section 8) and docs/SRS 1 (my requirements). Visual reference: /design (screen.png, code.html, DESIGN.md per screen).

My scope: /contract, /hub, /mobile, /golden. Never edit /web.

Stack: Python 3.11, FastAPI, Pydantic v2, SQLite, sse-starlette, pytest, Schemathesis. Flutter (Android), Dart, Riverpod, go_router, drift, onnxruntime (PP-OCRv5 mobile), supabase_flutter. Verify current package versions when installing.

Rules:
1. Contract v0 is add-only: never rename or remove a field or endpoint. Ignore unknown fields.
2. Safety: tablet, khata and money entries are risk_tier high and never auto-save. A sum mismatch is never auto-corrected: show both values and let the user choose.
3. Never invent numbers. Claims and metrics come only from golden/results/latest.json. No file means status not_run and metrics null.
4. The Flutter UI calls only the BrainEngine interface. MockBrainEngine and the real engine implement it.
5. Heavy work runs in background isolates. No backdrop blur, hard offset shadows only, at most 2 animated layers per screen, reduced motion supported.
6. Bundle fonts and images. No CDN or network assets at runtime.
7. No secrets in the repo. The Supabase service key lives only in a git-ignored local .env.
8. Small commits. Run the tests before saying a task is done. If two documents disagree or something is unclear, ask me instead of guessing. If you need a model file, tell me which one and where to put it; do not invent download links.

Commands (fill in as they are created): hub mock = PB_MODE=mock uvicorn hub.main:app --port 8001; hub real = uvicorn hub.main:app --port 8000; tests = pytest; mobile tests = flutter test.

Done means: tests pass, the endpoint or screen matches the document, fixtures and openapi.yaml are updated together.
```

## 3. Prompts

### H1. Contract and mock hub (3 December)

```
Read AGENTS.md and docs/Development Plan.md sections 3 and 8.1. Plan in 5 lines, then implement.
1. Create /contract/openapi.yaml (OpenAPI 3.1) for every endpoint, model, enum and error in section 3, including the optional `links` field on Entry, with realistic examples.
2. Create /contract/fixtures with one English, Vijayawada, 2026 dataset: 12 entries (two tablet, two khata including Ravi 4,200 overdue three weeks, one math entry with written total 230 and computed 225, plus todo, idea, schedule, place, thing), a graph, 4 runs with full traces (one flagged), claims (all not_run) and metrics (all null).
3. Create /hub (FastAPI, Pydantic v2) with PB_MODE=mock serving the fixtures from every endpoint, X-PB-Token check, CORS, and /v0/stream sending scripted entry.created, run.step and run.completed events every 5 seconds with ids.
4. Add run_mock.sh (port 8001) and a Bruno collection in /contract/bruno.
5. Add pytest contract tests that validate every response against openapi.yaml.
```

### H2. Real hub

```
Read AGENTS.md and docs/Development Plan.md section 4.2. Implement PB_MODE=real in /hub with SQLite: entries upsert with the revision rule (409 returning the current row), confirm rules (high risk needs acknowledged_crop, sum_mismatch needs choose.sum), graph assembled from entries and links, trace storage, image upload and fetch, event stream with a 200-event ring buffer and Last-Event-ID replay, sync/status, and claims and metrics read from golden/results/latest.json (not_run and null when missing). Keep mock mode working. Tests: 401, 404, 409, 422, idempotent POST, entry.created within 1 second of a POST, replay after reconnect, and a parity test that validates mock and real responses against the same schemas. Run Schemathesis and fix what it finds.
```

### H3. Supabase

```
Read docs/Development Plan.md section 8. Write /contract/supabase/migration.sql: tables entries, runs, claims, metrics, a private storage bucket `crops`, Row Level Security with owner = auth.uid(), Realtime enabled on entries and runs, and the functions upsert_entry(p jsonb) and confirm_entry(id, action, edits, choose, acknowledged_crop) with the same rules as the hub. Write /contract/supabase/seed.py that loads the fixtures using the service key from a local .env, and /golden/push_results.py that writes golden results into claims and metrics. Write a test with two accounts proving the second cannot read the first one's rows. No key in any committed file.
```

### H4. Flutter skeleton (3 to 4 December)

```
Read AGENTS.md. Create the Flutter app in /mobile (Android). Use Riverpod and go_router. Read /design/*/DESIGN.md and put the colours, type scale, radii and hard shadows into a ThemeData extension; bundle Bricolage Grotesque and Plus Jakarta Sans. Define the BrainEngine interface (watchEntries, scan, captureText, captureVoice, confirm, snooze, whereAmI, syncStatus, syncNow, traceFor, capabilities) and a MockBrainEngine that reads the fixtures from /contract/fixtures with 300 to 1500 ms delays. Build one navigation shell with Home, Map, Capture (centre), Reminders and Lab. Add reusable widgets: neo card, chip, button, bottom sheet, capture dock. No blur. Add widget tests for the theme and the mock engine.
```

### H5. Screens (run once per group)

```
Build these screens in /mobile: Home, Scan, Confirm, Reminders. Use /design/<folder>/screen.png and code.html only as visual reference; do not embed HTML or a WebView. Apply these fixes: tablets and money always appear under Needs you; a sum mismatch shows both values and the user picks; one primary save button; no truncated header; no invented numbers, show only values from BrainEngine. Build every state: empty, loading, offline, online, error, confirm. Use only BrainEngine. Add a widget test per state.
```

Repeat with these groups: (Capture, Graph, Entry detail, Settings), then (Glass Box, Where am I, Math pad). Pokedex-lite, Khata and Ask your brain only if you are ahead.

### H6. Engine spike, then pipeline (3 December, then 4 to 8 December)

```
Spike first. In a debug screen, run PP-OCRv5 mobile through onnxruntime on one photo and show seconds per page and memory. Schedule one local notification and show whether it fired with the phone in airplane mode. Tell me the numbers and which model files you need. Stop there.
```

After you have the numbers:

```
Implement the engine modules in /mobile/lib/engine behind BrainEngine: capture, OpenCV preprocess, OCR, router (load vocabulary and weights from a JSON file, abstain below 0.6 probability), rule-based extraction, math validator, risk tiers, decide step that writes a Trace for every run, drift storage with revision and outbox, reminders with exact alarms and battery-optimisation prompt. Everything heavy runs in an isolate and reports progress on a stream. Tests for each module with the golden fixtures.
```

### H7. Golden harness (4 December on)

```
Create /golden. Folders images, labels, results. Label format: one JSON per image with blocks [{type, text, fields, risk}]. splits.json: about 60% tune, 40% locked test, plus a separate test-only group. Add train_router.py (TF-IDF plus hand features, logistic regression, export vocabulary and weights as JSON for the app), run_python.py (router accuracy and abstain rate, math mismatch catch rate and false alarms, safety gate) and a Flutter debug screen that runs the images through the real engine and writes results JSON I can pull with adb. results/latest.json must hold one evidence block per claim and the metrics in the shape of /v0/claims and /v0/metrics. Hard gate: any high-risk entry saved without confirmation fails the run. Add .gitignore rules so images stay out of any public repo.
```

### H8. Sync

```
Implement outbox sync in /mobile: HubSyncClient (POST /v0/entries with retry, backoff and 409 handling) and SupabaseSyncClient (supabase_flutter, rpc upsert_entry, opt-in crop upload). The target is selectable in Settings: Strict offline, Laptop hub, Cloud. Tablet and khata entries do not sync unless the opt-in is on. Tests with a fake hub and a fake Supabase client.
```

## 4. Your golden notes: three rules

1. **Lock the test set first.** Choose the 40% test pages now and do not look at the results on them while tuning.
2. **Remove personal details** (names, numbers, addresses) from the pages, and keep the images in a private repo.
3. **Say what it proves.** Results on your own handwriting prove that, not handwriting in general; the 10 pages by Nikhil or Sadik cover that gap. To label faster, run OCR first and correct its output instead of typing every label.
