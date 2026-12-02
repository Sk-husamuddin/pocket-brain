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