# Pocket Brain SRS 1 of 3: Husamuddin

**Role:** Backend, mobile engine, Flutter app screens, integration, claims ledger, certification Version: 0.1, 2 December 2026. Status: living document (scope is not locked; interfaces are versioned and add-only).

## 1. Introduction

### 1.1 Purpose

This document specifies what Husamuddin builds for Pocket Brain and what the other two parts of the team can rely on him for. It is the owner document for the **Contract v0** that Sadik (web) and Nikhil (mobile UI) build against.

### 1.2 Product in one paragraph

Pocket Brain is an offline-first Android second brain built in Flutter. A photo, voice note or text becomes a structured entry (to-do, idea, schedule, tablet reminder, khata line, math, place, recognised thing). Perception, routing, validation, reminders and the agent loop run on the phone. When online, entries sync to a cloud vault that feeds a web graph, and heavier reasoning can run on a laptop hub or cloud agent. Demo and test device: Samsung Galaxy M15 (8 GB RAM, 128 GB).

### 1.3 Scope of this part

In scope: the contract, the laptop hub and cloud backend, sync, cloud agents, the on-device engine (Dart), the local database and reminders, the Flutter app screens built from Nikhil’s designs, integration of all parts, the claims ledger and the certification checklist. Out of scope: web screens (Sadik), the visual design and design kit (Nikhil), reinforcement learning (set aside), iOS (later).

### 1.4 Definitions

- **Engine:** the on-device pipeline, database, reminders and agent loop, behind the BrainEngine interface.
- **Hub:** the laptop-run backend used when the jury demo needs strong reasoning and a network is available.
- **Pack:** a plug-in module (vocabulary, schema, validators) for a note type.
- **Contract:** the versioned data formats and API listed in section 4.
- **Claims ledger:** a table of every claim we make to the jury, with the test that proves it and its offline/online status.

## 2. Overall description

### 2.1 Operating environment

Android (primary), Flutter and Dart on the phone; SQLite as source of truth; ONNX Runtime for PP-OCRv5 mobile; OpenCV for clean-up; MobileCLIP-S0 for recognition; optional SmolLM2-135M; offline model budget at most 200 MB. Backend: Python (FastAPI plus LangGraph or CrewAI for agents) on the laptop and a cloud project (Supabase: Postgres, Auth, Realtime, Storage).

### 2.2 Constraints

- Offline phone features must work in airplane mode.
- Heavy work (OCR, speech, recognition) runs in a background isolate so the UI never drops frames.
- SymPy, LangGraph and CrewAI do not run inside Flutter; they are online/hub only.
- PP-OCRv5 does not read Telugu script; demos use English or English-spelled names.
- Contract changes are add-only within a version. Never rename or remove a field.

### 2.3 Assumptions and open items

- Nikhil does not know Flutter, so Husamuddin builds the Flutter screens from Nikhil’s designs. Finals are on 11 and 12 December 2026.
- First voice language, version-1 focus group and venue name are undecided.

## 3. Functional requirements: mobile engine

| ID | Requirement | Priority |
| --- | --- | --- |
| ENG-01 | Accept image, voice transcript or text and return a ScanResult containing blocks, each with type, text, confidence and risk tier. | Must |
| ENG-02 | Clean the photo (deskew, contrast) with OpenCV and read it with PP-OCRv5 on-device, in an isolate. | Must |
| ENG-03 | Route each block to a pack (to-do, idea, schedule, tablets, khata, math, other, unsure) using TF-IDF plus hand features with abstention. | Must |
| ENG-04 | Extract fields by rules; use the tiny LLM only as a fallback, with constrained JSON. | Should |
| ENG-05 | Apply validators and risk tiers: low auto-saves; medium auto-saves only if confident and unflagged; high (money, payee, tablets) always needs confirmation. | Must |
| ENG-06 | Store entries in SQLite with id (UUID), revision and an outbox row per change. | Must |
| ENG-07 | Schedule local reminders with the OS (exact alarms, battery-optimisation prompt), with done and snooze actions, and refill a rolling window at each sync. | Must |
| ENG-08 | Provide an on-device math evaluator (sums, percentages, GST, EMI, units, dates) and check totals the user wrote. | Should |
| ENG-09 | Provide where-am-I: one-shot GPS fix with accuracy and age, nearest place from the clipped GeoNames list, 30 to 50 landmarks, and a labelled Demo location toggle. | Should |
| ENG-10 | Provide Pokedex-lite: MobileCLIP embedding against a personal gallery, teach-by-one-photo, never identify medicines, mushrooms or berries by looks. | Could |
| ENG-11 | Run the agent loop (perceive, plan, act, verify, remember, follow up) with rules and constraints; emit an AgentTrace for every run. | Must |
| ENG-12 | Log events (shown, opened, done, snoozed, dismissed) from day one. | Should |
| ENG-13 | Expose everything above to the UI only through the BrainEngine interface (section 4.4), so a mock engine can replace it. | Must |

## 4. Functional requirements: contract and backend

### 4.1 Contract rules

CONT-01: Contract v0 is published in a repository folder (`/contract`) as JSON Schema plus an OpenAPI file. CONT-02: Versions are add-only: new optional fields and endpoints are allowed; renames and removals are forbidden within a version. CONT-03: A capabilities list reports which features exist; clients show or hide features from it. CONT-04: A mock server and a fixtures folder (sample entries, traces, graph) ship with the contract so others can start on day one.

### 4.2 Data formats (v0)

- **Entry:** id, type, title, body, tags, created\_at, updated\_at, revision, source (photo, voice, text), status (saved, needs\_confirm), confidence, risk\_tier, crop\_ref, due\_at, done.
- **Event:** id, entry\_id, kind, ts.
- **AgentTrace:** run\_id, entry\_id, steps, where each step has stage, input\_ref, output, confidence, duration\_ms. Stages include preprocess, ocr, route, extract, validate, decide, act.
- **Capabilities:** version, features (key to boolean), mode (offline, online, hub).

### 4.3 Backend API (v0)

- GET /v0/capabilities
- GET /v0/entries?since=
- POST /v0/entries (idempotent on id plus revision)
- GET /v0/graph
- GET /v0/trace/{entry\_id}
- GET /v0/stream (live updates for the graph)
- POST /v0/assist (cloud or hub reasoning on a redacted line)

### 4.4 BrainEngine interface (Dart)

watchEntries, scan(image), captureText(text), captureVoice(), confirm(entry\_id, edits), snooze(entry\_id), whereAmI(), syncStatus, syncNow(), traceFor(entry\_id). A **MockBrainEngine** returns fixture data with realistic delays and ships first.

### 4.5 Sync

SYNC-01: Local SQLite is the source of truth; every change enters the outbox. SYNC-02: Sync on app open, connectivity return, a periodic background job and a Sync now button; photos only on Wi-Fi or charging. SYNC-03: Upserts are idempotent by UUID plus revision; one Markdown file per entry in the vault. SYNC-04: Version 1 is one-way phone to cloud; version 2 is two-way for done, title and tags, keeping both on conflict. SYNC-05: Upload text and small crops, not raw photos; tablets and khata are opt-in; sensitive data never uploads.

### 4.6 Cloud and hub agents

AGT-01: Weekly review, linking new ideas to older notes and resurfacing stale ones. AGT-02: Cloud assist resolves unsure lines with a larger model on redacted text. AGT-03: When internet is present during a demo, the app may call the hub for strong reasoning; it must fall back silently to on-device behaviour if the hub is unreachable. AGT-04: Markdown vault is readable in Obsidian through an S3 mirror plugin or Remotely Save.

## 5. Integration and certification

INT-01: Publish Contract v0 and the mock server by 3 December. INT-02: Build the end-to-end thin slice on mocks: photo, text, saved note, shown on web. INT-03: Run an early engine spike before anything else on the phone: PP-OCRv5 on the M15 (seconds per page) and one local notification firing in airplane mode. INT-04: Integrate every 2 to 3 days; swap mock for real behind the same interfaces. INT-05: Keep a **claims ledger** (claim, offline/online, test, last pass date). Nothing is said to the jury that is not in the ledger. INT-06: Certification checklist before finals: airplane-mode mixed-page demo, reminders firing, Wi-Fi-on cloud assist, new node on the graph, where-am-I demo, battery and thermal check on the M15. INT-07: Feature freeze at the end of 9 December; it is a deadline, not a lock. 10 December is rehearsal and fixes only.

## 6. Non-functional requirements

- **Performance:** UI at 60 fps (16 ms per frame); scan result shown within a time measured and recorded on the M15; animation only on transform and opacity.
- **Reliability:** no data loss on crash; outbox retries with backoff; reminders survive reboot.
- **Privacy:** one-shot location fix, no background tracking; audio never stored; passwords and ID numbers never uploaded.
- **Security:** treat photos as untrusted input; optional security layer (hidden text, altered ink, QR payee check, injection detector, hash-chained audit log) is an add-on, not the base.
- **Size:** offline models at most 200 MB total; map pack bundled if about 50 MB or less, else side-loaded.
- **Maintainability:** packs and tools are plug-in modules; no pack touches another pack's tables.

## 7. Deliverables

1. Contract v0 folder, mock server, fixtures, capability list.
2. Laptop hub and cloud backend with sync and agents.
3. Working engine behind BrainEngine, plus MockBrainEngine.
4. Integration builds (web on real backend, mobile on real engine).
5. Claims ledger and certification results.

## 8. Acceptance criteria

- A photo of a mixed page taken in airplane mode produces separated blocks; low-risk blocks auto-save; tablets and mismatched sums ask for confirmation with the crop.
- A reminder set offline fires on the M15 with the app closed.
- A change made on the phone appears as a new graph node on the web after sync.
- Turning the hub off during the demo does not break any screen.
- Every claim in the pitch has a passing ledger row.

## 9. Cut order if time runs short

Pokedex-lite, Khata, Ask your brain, cloud assist and the tiny LLM, in that order. Reinforcement learning stays set aside. Never cut the engine spike, reminders, sync or the claims ledger.

## 10. Schedule to finals (2 to 12 December)

Finals are on 11 and 12 December, so the build has nine days and a fixed order: engine and Flutter screens advance together on the mock engine, and the real engine replaces the mock screen by screen.

| Dates | Engine and backend | Flutter app | Integration |
| --- | --- | --- | --- |
| 2 to 3 Dec | Contract v0, mock server and fixtures (to Sadik by 3 Dec); engine spike on the M15 (OCR seconds per page, one notification in airplane mode) | Skeleton, design tokens, MockBrainEngine, Home and Scan on mock data | Thin slice: photo to saved note on mocks |
| 4 to 5 Dec | Router, validators, SQLite, local reminders | Confirm, Reminders, text and voice capture, Settings on mock data | Real engine replaces the mock on Scan and Reminders |
| 6 to 7 Dec | Outbox, Supabase sync, Markdown vault, live stream | Graph, Entry detail, sync status chip | A new node appears on the web graph after phone sync |
| 8 Dec | Where-am-I, math pad, hub fallback | Where am I, Math pad, Glass Box | Web app on the real backend |
| 9 Dec | Certification checklist and claims ledger | Bug fixes only | Full run; feature freeze at end of day |
| 10 Dec | Rehearsal on the M15: airplane-mode demo, hub-off test | Fixes only | Fallbacks ready: Demo mode and mock engine |
| 11 to 12 Dec | Finals | Finals | Finals |

Must-have for 11 December: ENG-01 to ENG-07, ENG-11 and ENG-13, sync, the web graph, Glass Box and the claims ledger. Everything else is only if the schedule is ahead.
