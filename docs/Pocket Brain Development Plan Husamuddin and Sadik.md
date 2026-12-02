# Pocket Brain Development Plan: Husamuddin (backend, mobile) and Sadik (web)

Version 0.1, 2 December 2026. The designs are accepted with a fix list (section 1). Development runs as two parallel tracks that meet at **Contract v0**, which Husamuddin publishes on 3 December and Sadik builds the whole web dashboard against. Finals are on 11 and 12 December.

## 1. Design review result

The Stitch designs cover every screen in the SRS (14 mobile, 5 web) in one consistent style, so development starts now. One web screen is missing and ten things need changing; none of them blocks the start.

**Design system:** Neo-Comic Playbook: cream canvas, ink-black outlines, hard offset shadows, Bricolage Grotesque for headings and Plus Jakarta Sans for body. Colours: lime #10e896, violet #a855f7, marigold #fbbf24, pink #ff5c8d, sky #38bdf8, ink #1e1b4b. This replaces the dark glassy look from the earlier brief. Keep it: flat hard shadows are cheaper than blur on the Galaxy M15. Entry type colours follow the design: Ideas green, Tasks violet, People marigold, Things pink.

| ID | Where | Problem | Decision | Owner |
| --- | --- | --- | --- | --- |
| F1 | Web 05 Entry list and vault detail | The folder in the zip is empty: no code, no screenshot. | Sadik builds it from WEB-L1 and WEB-L2 in the same style. | Sadik |
| F2 | Web 04 Judge dashboard | Numbers are invented: 84.2% zero-tap, 1,420 traces, 242 ms, 44 ms, 38 tests passed, a commit hash, passed 2 Dec. It also names Tesseract, NCNN and whisper.tflite, which we do not use. | Every value comes from GET /v0/claims and /v0/metrics. A value shows as not measured until a real test run exists. Mock mode shows a SAMPLE DATA badge. | Sadik (UI), Husamuddin (data) |
| F3 | Web 03 and mobile 03 | A wrong sum is auto-corrected ("225 (Corrected)", "Fixed in note draft"). | Never auto-correct. Status is needs\_confirm, both values are shown, the user picks. | Both |
| F4 | Mobile 02 Scan | A tablet line sits under "Saved (2)". | Tablets and money always sit under "Needs you". | Husamuddin |
| F5 | Mobile navigation | Three different bottom bars across screens. | One shell: Home, Map, Capture (centre), Reminders, Lab. Settings opens from Home. | Husamuddin, Nikhil to confirm |
| F6 | All screens | Images load from lh3.googleusercontent.com; fonts and Tailwind load from CDNs. The offline demo would break. | Bundle fonts and images. Install Tailwind as a build dependency on web. | Both |
| F7 | Mobile effects | 28 backdrop-blur uses plus ping and spin animations in the code. | Drop blur, keep hard shadows, at most 2 animated layers per screen. | Husamuddin |
| F8 | Claim wording | "No Supabase", "zero raw photo upload", "tablets only in volatile RAM", "air-gapped" next to Sync and WhatsApp buttons, "zero hallucination". These contradict our plan (Supabase sync, opt-in crops, reminders that survive reboot). | Reword each into a claim the ledger can prove. | Both |
| F9 | Sample data | Hyderabad landmarks against a Vijayawada map pack; 2024 dates; Ravi's entry differs between Home and Khata; a Bengali and Taka sample although PP-OCRv5 does not read Bengali. | One fixture set: English text, Vijayawada places, 2026 dates. | Husamuddin |
| F10 | Polish | Home header cut off ("Cognitive Da..."), "ZAP!" over the node count, clipped 16MS chip, two save buttons on Confirm, "Sadik's Web Frontend" in the web header, "Pocket Dex" with a Pikachu label. | Fix in the build. Rename to "Pocket Finds" and remove the Pikachu text. | Each owner |

## 2. How the pieces fit

| Part | Technology (verify current versions when you install) | Owner |
| --- | --- | --- |
| Phone app and engine | Flutter and Dart, Riverpod, go\_router, drift (SQLite), onnxruntime with PP-OCRv5 mobile, OpenCV for clean-up, flutter\_local\_notifications with the exact-alarm permission | Husamuddin |
| Hub API | Python 3.11, FastAPI, Pydantic v2, SQLite, sse-starlette, LangGraph for agents | Husamuddin |
| Cloud sync | Supabase Postgres and Storage, written by the phone and read by the web app (section 8) | Husamuddin |
| Web dashboard | React 18, Vite, TypeScript, Tailwind (build time), TanStack Query, Zustand, Cytoscape.js or react-force-graph, Playwright | Sadik |
| Contract | OpenAPI 3.1 file at /contract/openapi.yaml plus fixtures; TypeScript types generated with openapi-typescript | Husamuddin writes, Sadik consumes |

**Data flow:** the phone captures and runs the engine, saves to local SQLite, and pushes changes from an outbox with POST /v0/entries to the hub. The hub stores them, builds the graph and emits live events. The web app reads from the hub and listens to the event stream. The web app never talks to the phone. In the hub profile it only talks to the hub; in the cloud profile it only talks to Supabase (section 8).

**Phone to laptop without venue Wi-Fi:** use the phone hotspot, or USB with `adb reverse tcp:8000 tcp:8000` so the phone reaches the hub at localhost:8000.

**Three base URLs, one contract.** The web app only needs a base URL:

- Hub: `http://<laptop-ip>:8000/v0` (real data)
- Mock: `http://localhost:8001/v0` (same app started with `PB_MODE=mock`, serving fixtures, so every URL and shape is identical)
- Cloud: Supabase directly, through the cloud profile in section 8

## 3. Contract v0 (the API Sadik builds against)

### 3.1 Conventions

| Topic | Rule |
| --- | --- |
| Format | JSON, UTF-8. Ids are UUIDs. Times are ISO 8601 in UTC (the UI converts to IST). |
| Auth | Header `X-PB-Token: <token>` on every call except /health. The event stream also accepts `?token=` because a browser EventSource cannot set headers. |
| CORS | Hub allows any origin in demo mode. |
| Versioning | The path carries v0. Only add optional fields and new endpoints. Never rename or remove. Ignore unknown fields. |
| Errors | `{"error":{"code":"validation_error","message":"...","details":[{"field":"type","issue":"unknown value"}]}}` with codes validation\_error (422), not\_found (404), unauthorized (401), conflict (409, body also has the current record), hub\_unavailable (503). |
| Paging | `?limit=50&cursor=<opaque>`; the response has `next_cursor` or null. |
| Null | A value that is not measured or not known is null, never 0 or a made-up number. |

### 3.2 Data models

**Entry**

| Field | Type | Notes |
| --- | --- | --- |
| id | uuid | Created by the phone. |
| type | enum | todo, idea, schedule, tablet, khata, math, place, thing, other, unsure |
| title, body | string |  |
| fields | object | Type specific, e.g. tablet: drug, dose, times, days. khata: person, amount, direction. math: expression, written\_total, computed\_total. |
| tags | string\[\] |  |
| source | enum | photo, voice, text |
| status | enum | saved, needs\_confirm, discarded |
| risk\_tier | enum | low, medium, high. Tablets and money are always high. |
| confidence | number or null | 0 to 1 |
| flags | object\[\] | e.g. `{"code":"sum_mismatch","written":230,"computed":225}` |
| due\_at | datetime or null |  |
| done | boolean |  |
| crop\_ref | string or null | Name of the crop image, if uploaded. |
| created\_at, updated\_at | datetime |  |
| revision | integer | Starts at 1, increases on every change. |

**Trace** (one run of the pipeline for one entry)

```json
{
  "run_id": "uuid", "entry_id": "uuid", "started_at": "2026-12-07T10:00:00Z",
  "mode": "on_device", "total_ms": 91,
  "steps": [
    {"stage": "preprocess", "status": "done", "ms": 18, "confidence": 0.99,
     "summary": "Deskewed 14.2 degrees", "output": {}, "image_ref": "cleaned.jpg"},
    {"stage": "validate", "status": "flagged", "ms": 8, "confidence": 1.0,
     "summary": "Sum mismatch 225 vs 230", "output": {"rule": "sum_invariant"}}
  ],
  "decision": {"action": "asked", "reason_codes": ["risk_tier_high", "sum_mismatch"],
               "explanation": "Saved nothing automatically: tablet line and a wrong sum."}
}
```

Stages in order: preprocess, ocr, route, extract, validate, decide, act. Step status: done, running, flagged, skipped. Mode: on\_device, hub, cloud. Decision action: auto\_saved, asked, sent\_to\_assist.

**Graph**

```json
{"nodes": [{"id": "uuid", "entry_id": "uuid", "label": "Ravi Khata Balance",
            "type": "khata", "group": "people", "weight": 3, "stale": true,
            "created_at": "..."}],
 "edges": [{"source": "uuid", "target": "uuid", "kind": "related", "weight": 0.8}],
 "total": 312, "capped": true}
```

`group` is one of ideas, tasks, people, things and decides the colour.

**Capabilities**

```json
{"contract": "v0", "mode": "hub", "server_time": "...",
 "features": {"ocr_on_device": true, "agent_loop": true, "math_invariants": true,
              "cloud_assist": false, "where_am_i": true, "khata": true,
              "vault_sync": true, "speech_transcribe": true, "pokedex": false,
              "stage_images": true}}
```

The web app shows a feature only when its flag is true.

### 3.3 Endpoints

| Method and path | Purpose | Called by |
| --- | --- | --- |
| GET /v0/health | Is the server up (no token). Returns `{"ok":true,"mode":"hub"}`. | Web, phone |
| GET /v0/capabilities | Mode and feature flags. | Web, phone |
| GET /v0/entries | List entries. Filters: `since`, `type`, `status`, `q`, `limit`, `cursor`. | Web |
| GET /v0/entries/{id} | One entry. | Web |
| POST /v0/entries | Create or update an entry (idempotent). | Phone |
| POST /v0/entries/{id}/confirm | Confirm, edit or discard a pending entry. | Web, phone |
| GET /v0/entries/{id}/markdown | The vault file for the entry (text/markdown with YAML header). | Web |
| GET /v0/graph | Nodes and edges. Filters: `type`, `q`, `limit`. | Web |
| GET /v0/runs | Recent pipeline runs (summary), newest first. | Web |
| GET /v0/trace/{entry\_id} | Full trace for one entry. | Web |
| GET /v0/trace/{entry\_id}/images/{name} | A stage image (original, cleaned, crop). | Web |
| POST /v0/entries/{id}/images/{name} | Upload a crop (multipart). Only after the user opts in. | Phone |
| GET /v0/stream | Live events (server-sent events). | Web |
| GET /v0/claims | The claims ledger. | Web |
| GET /v0/metrics | Measured numbers for the judge dashboard. | Web |
| GET /v0/sync/status | Waiting count, last sync, vault hash. | Web, phone |
| POST /v0/sync/now | Ask the hub to push to the cloud now. | Web |
| POST /v0/assist | Hub or cloud reasoning on a redacted line. | Phone only |

### 3.4 Endpoint details

**GET /v0/entries**: `GET /v0/entries?since=2026-12-02T18:00:00Z&type=khata&limit=20`. Returns `{"items":[Entry...],"next_cursor":null,"server_time":"..."}`. `since` returns entries whose updated\_at is later. `q` searches title, body and tags (simple contains).

**POST /v0/entries**: body is a full Entry. If the id is new, the server creates it (201). If the id exists and the revision is higher than stored, it updates (200). If the revision is equal or lower, it returns 409 with the current Entry and changes nothing, so a retry never duplicates. Response body is the stored Entry.

**POST /v0/entries/{id}/confirm**

```json
{"action": "confirm",
 "edits": {"title": "Azithromycin 500mg", "fields": {"dose": "500 mg"}},
 "choose": {"sum": "computed"},
 "acknowledged_crop": true}
```

`action` is confirm or discard. `choose.sum` is written or computed and is required when the entry has a sum\_mismatch flag. For a high-risk entry the server refuses (422) unless `acknowledged_crop` is true; the web app sets it only after the crop image was shown. The response is the updated Entry with status saved (or discarded) and revision plus 1.

**GET /v0/trace/{entry\_id}/images/{name}**: returns image/jpeg. If no image was uploaded, returns 404 with code not\_found. The web app then shows a labelled placeholder, never an error screen.

**GET /v0/runs**: `?limit=20`. Returns `{"items":[{"run_id","entry_id","title","started_at","total_ms","decision_action","flagged":true}]}`. The Agent Theatre list uses this; one run opens through /v0/trace/{entry\_id}.

**GET /v0/graph**: capped at 300 nodes by default (`limit`). When more exist, `capped` is true and `total` has the full count. Edges only connect nodes in the response.

**GET /v0/claims**

```json
{"as_of": "2026-12-09T08:00:00Z",
 "items": [{"id": "c1", "claim": "Scan to saved note works in airplane mode",
            "mode": "offline", "status": "pass",
            "test_ref": "golden/airplane_mixed_page", "last_pass_at": "2026-12-09T07:40:00Z",
            "evidence": {"metric": "scan_to_result_ms_p50", "value": 2300, "n": 30,
                         "device": "Galaxy M15"}}]}
```

`mode` is offline, online or both. `status` is pass, fail or not\_run. Never show a claim as passed unless status is pass. A claim with not\_run shows as not tested.

**GET /v0/metrics**: all values are nullable and come with `n` (sample size) and `measured` (boolean):

```json
{"as_of": "...", "device": "Galaxy M15", "n_traces": 60, "measured": true,
 "zero_tap_rate": 0.62, "clarifications_per_entry": 0.4, "clashes_caught": 9,
 "silent_failures": 0, "suggestions_accepted_rate": null,
 "latency_ms": {"p50": 2300, "p95": 4100}}
```

(Numbers above only show the shape; real values come from the golden run.)

**GET /v0/sync/status**: `{"mode":"hub","outbox_waiting":3,"last_sync_at":"...","vault_hash":"sha256:...","cloud":{"enabled":false}}`.

### 3.5 Live events: GET /v0/stream

Server-sent events. Connect with `new EventSource(base + '/stream?token=...')`. The server sends a `ping` comment every 15 seconds. Each event has an increasing `id`; after a reconnect the browser sends Last-Event-ID and the server replays what was missed (last 200 events).

| Event | Data | Web reaction |
| --- | --- | --- |
| entry.created | Entry | Add a graph node with a ripple; refresh lists. |
| entry.updated | Entry | Update node, panel and lists. |
| run.step | `{run_id, entry_id, step}` | Light up the next step in the Agent Theatre. |
| run.completed | `{run_id, entry_id, decision}` | Show the verdict. |
| sync.status | same as /v0/sync/status | Update the chips. |
| capabilities.changed | Capabilities | Reload capabilities and hide or show features. |

### 3.6 Which screen uses which endpoint

| Web screen | Endpoints and events |
| --- | --- |
| Knowledge Constellation (graph) | capabilities, graph, entries/{id}, stream (entry.created, entry.updated) |
| Agent Theatre | runs, trace/{entry\_id}, stream (run.step, run.completed); replay speed is client side from the stored trace |
| Glass Box Viewer | entries (entry picker), trace/{entry\_id}, trace/{entry\_id}/images/{name} |
| Judge Dashboard | claims, metrics, capabilities |
| Entry Vault and List (web 05) | entries, entries/{id}, entries/{id}/markdown, entries/{id}/confirm |
| Backend and Connection | health, capabilities, sync/status, sync/now, stream; switching base URL; Demo mode |

## 4. Husamuddin's track: backend, mobile, testing and data

### 4.1 Repository layout

`/contract` (openapi.yaml, fixtures, Bruno collection), `/hub` (FastAPI), `/mobile` (Flutter), `/web` (Sadik), `/golden` (images, labels, scripts, results).

### 4.2 Hub build order

1. **Mock mode first.** The FastAPI app reads `/contract/fixtures` and returns them from every endpoint. The stream emits scripted events every few seconds so Sadik sees live behaviour from day one.
2. **Real mode.** SQLite tables for entries, events, runs and steps, images and the sync log. The graph is built on every write: one node per entry, edges for shared tags, the same person name or text similarity above a threshold. The stream keeps a ring buffer of the last 200 events for Last-Event-ID replay.
3. **Safety rules live on the server too.** Confirming a high-risk entry needs `acknowledged_crop`; an entry with a sum\_mismatch flag needs `choose.sum`.
4. **Claims and metrics read `golden/results/latest.json` only.** Nothing is typed in by hand. No results file means every claim is not\_run and every metric is null.
5. **Parity test.** Every fixture and every real response is validated against the same schemas in openapi.yaml, so mock and real cannot drift.
6. **Cloud sync to Supabase last**, after the hub works: the phone syncs to Supabase directly (section 8).

### 4.3 Mobile engine and app

| Module | Approach |
| --- | --- |
| Capture | Camera, voice and text input; everything heavy runs in a background isolate and the UI listens to a progress stream. |
| Preprocess and OCR | OpenCV deskew and contrast, then PP-OCRv5 mobile through onnxruntime. Measure seconds per page on the M15 on 3 December before building anything on top. |
| Router | Trained in Python (TF-IDF plus hand features: has digit, currency, time, drug-like word, line length; logistic regression). Export vocabulary and weights as JSON; Dart computes the score. If the top probability is below 0.6 the type is unsure and the line goes to Needs you. |
| Extract and validate | Rules first. Math: a small expression parser compares the written total with the computed one. Tablets, khata and money are always high risk. |
| Decide | Low risk saves automatically; medium saves only if confident and unflagged; high always asks. Every run writes a Trace. |
| Store | drift (SQLite) with revision and an outbox row per change. |
| Reminders | Exact-alarm permission and battery-optimisation prompt, a rolling window of scheduled alarms, done and snooze actions. Test with the app closed and after a reboot. |
| Sync | The outbox pushes to POST /v0/entries with retry and backoff. |
| BrainEngine | The only thing the UI calls. MockBrainEngine ships first with fixtures. |
| Theme | Tokens from the Neo-Comic DESIGN.md in a ThemeData extension, fonts bundled in pubspec, hard shadows as offset BoxShadow with zero blur. |

Flutter build order: skeleton, theme, one navigation shell (F5), MockBrainEngine, then Home, Scan, Confirm, Reminders, Capture, Graph, Entry detail, Settings, then Glass Box, Where am I and Math pad.

### 4.4 Golden datasets and model verification

| Set | Content | Used for |
| --- | --- | --- |
| G1 Page photos | 60 photos: 20 neat English handwriting, 20 messy, tilted or dim, 20 mixed pages (tablet, money, sum, to-do, idea). Written by three different people. One label file per photo: blocks with type, text, fields, risk. | Whole pipeline, OCR error, latency |
| G2 Router lines | 200 short lines across todo, idea, schedule, tablet, khata, math, other, plus 30 ambiguous ones. | Router accuracy, abstain rate |
| G3 Math lines | 30 lines: 20 correct sums, 10 wrong. | Sum validator |
| G4 Safety set | 25 tablet and money lines in odd formats. | Safety gate |

Husamuddin writes G1 from his own handwritten notes (private repo, personal details removed). Split it before any tuning: about 60% for tuning the router and the clean-up settings, 40% locked as the final test and not touched until certification. Add 10 test-only pages written by Nikhil or Sadik, so the claim is not about one handwriting. PP-OCRv5 is used as shipped: the notes train the router and set thresholds, they do not fine-tune the OCR model.

| Check | How | Target (provisional until the first run on 5 December) |
| --- | --- | --- |
| Scan to result time | 30 runs on the M15, p50 and p95 | Measure first; quote only the measured value |
| OCR character error | G1 neat pages | Measure first; set the claim from the result |
| Router accuracy | G2, answered lines only | 85% or better, abstain at most 20% |
| Sum mismatch caught | G3 | 10 of 10 wrong sums caught, 0 false alarms on the 20 correct |
| High-risk auto-save | G1 and G4 | 0. This is a hard gate: any tablet or money line saved without confirmation fails the build. |
| Reminder fires | App closed, then after reboot | 10 of 10 |
| Model parity | Same 10 images through Python and Dart OCR | Same text, or differences explained |

A script in `/golden` runs the checks and writes `results/latest.json` with one evidence block per claim. For the phone, a debug screen runs the G1 images through the real engine and writes the same JSON; pull it with `adb pull`. The hub serves that file as /v0/claims and /v0/metrics.

### 4.5 API testing

- **Contract tests (pytest and httpx):** every endpoint with the happy path, 401, 404, 409 and 422.
- **Schemathesis** fuzzing against openapi.yaml.
- **Idempotency:** posting the same entry and revision twice gives 409 and no duplicate.
- **Stream:** connect, post an entry, expect entry.created within 1 second; reconnect with Last-Event-ID replays missed events.
- **Graph speed:** 300 nodes in under 200 ms on the laptop.
- **Bruno collection** in `/contract/bruno` so Sadik can try every call himself.

### 4.6 Husamuddin's daily plan

| Date | Hub and contract | Mobile | Testing and data |
| --- | --- | --- | --- |
| 2 Dec | Draft openapi.yaml and fixtures from section 3 | Create the Flutter project |  |
| 3 Dec | Publish Contract v0, mock mode, Bruno collection | Engine spike on the M15: OCR seconds per page, one notification in airplane mode; theme tokens | pytest scaffold; Sadik confirms the fields |
| 4 Dec | Real entries, graph, confirm | Shell, Home, Scan on MockBrainEngine | Collect 30 page photos |
| 5 Dec | Event stream, runs, traces | Confirm and Reminders on the mock; real engine on Scan | First golden run; integration 1 |
| 6 Dec | Sync endpoints, image upload | Router and validators in the engine; Capture and Graph screens | Router training and export; more photos |
| 7 Dec | Claims and metrics from golden results | Entry detail, Settings; reminders after reboot | Integration 2; Schemathesis |
| 8 Dec | Hub fallbacks | Where am I, Math pad, Glass Box on the phone | Certification run 1 |
| 9 Dec | Freeze | Fixes only | Certification run 2; ledger final |
| 10 Dec | Rehearsal | Rehearsal | Airplane-mode demo, hub-off test |

## 5. Sadik's track: web dashboard

### 5.1 Setup

- Vite, React, TypeScript. Tailwind installed as a build dependency, with colours, fonts and radii copied from the Neo-Comic DESIGN.md into tailwind.config. Fonts self-hosted (for example with @fontsource), no CDN links.
- Types come from the contract: `npx openapi-typescript ../contract/openapi.yaml -o src/api/types.ts`.
- Environment: `VITE_API_BASE` and `VITE_API_TOKEN`. Start against the mock (`PB_MODE=mock`, port 8001); Husamuddin adds a one-command run script on 3 December.

### 5.2 Structure and data layer

- `src/api/client.ts`: fetch wrapper that reads the current base URL from a store, adds the token, and turns error bodies into one error type.
- `src/api/sse.ts`: one EventSource for the whole app, an event bus, automatic reconnect, and a connection state shown in the header chip.
- TanStack Query for fetches. Stream events patch or invalidate the cached data (entry.created adds a node; run.step advances the Theatre).
- Stores: selected backend profile (hub, mock, cloud), capabilities, demo mode.
- Rules: no data typed into components, every feature gated by capabilities, every screen has empty, loading, offline, error and populated states.

### 5.3 Screens

| Screen | Build notes | Done when |
| --- | --- | --- |
| Shell | Header tabs, backend selector, chips (mode, queued count, connection). Remove the "Sadik's Web Frontend" label. | Switching backend reloads all data. |
| Knowledge Constellation | Cytoscape or force graph, 300 node cap, colour by `group`, ripple on entry.created, side panel from /entries/{id}, type filters, search through `q`. | A new entry on the hub appears as a node within 2 seconds. |
| Agent Theatre | /runs list, steps from the trace, live updates from run.step and run.completed, replay at 0.5x, 1x, 2x, instant from the stored trace. | The six or seven steps light up in order and the verdict shows the reason codes. |
| Glass Box Viewer | Entry picker, stage stepper, original versus cleaned image, fields table. Missing image: labelled placeholder. | Any fixture entry opens with all stages. |
| Judge Dashboard | /claims and /metrics only. A null metric shows "not measured". Honest limits panel text comes from the ledger. | No number on screen that is not in the API response. |
| Entry Vault and List (web 05) | Table with type, due date, status, source, plus a right drawer with the Markdown preview. Confirm flow: show the crop first, then enable Confirm, then send `acknowledged_crop`. | A needs\_confirm tablet entry cannot be confirmed before the crop was viewed. |
| Backend and Connection | Profiles with their URLs, /health ping, capabilities matrix from /capabilities, request log, Sync now, Switch to mock. | Pulling the hub off the network switches to the mock and shows a Demo mode badge. |

### 5.4 Tests (Playwright)

1. Graph loads from the mock and shows nodes.
2. A scripted stream event adds a node.
3. Glass Box for a fixture entry shows every stage and a placeholder for a missing image.
4. Judge dashboard shows "not measured" for null metrics.
5. High-risk confirm stays disabled until the crop is viewed.
6. Hub unreachable switches to Demo mode.

Also check the layout at 1920 x 1080 and 1280 x 720 (the projector).

### 5.5 Sadik's daily plan

| Date | Work |
| --- | --- |
| 3 Dec | Scaffold, tokens, fonts, shell, API client and event hook on the mock. Confirm the field names in section 3.2. |
| 4 Dec | Knowledge Constellation with side panel and capability gating. |
| 5 Dec | Entry Vault and List (web 05), confirm flow, Connection screen. Integration 1 on the real hub. |
| 6 Dec | Agent Theatre with the live stream. |
| 7 Dec | Glass Box with stage images. Integration 2. |
| 8 Dec | Judge Dashboard on /claims and /metrics. |
| 9 Dec | Demo mode, polish, Playwright suite. Freeze at the end of the day. |
| 10 Dec | Rehearsal at projector resolution. Fixes only. |

## 6. Working together

- **One source of truth:** `/contract`. A change is a pull request touching openapi.yaml and the fixtures, announced in the group, add-only.
- **An endpoint is done when:** it is in openapi.yaml, the fixture exists, the mock returns it, the pytest passes, a Bruno example exists, and Sadik has seen it render.
- **Integration points:** 5 December (graph and entries on the real hub), 7 December (stream and traces), 9 December (claims and metrics from real results). Feature freeze at the end of 9 December.
- **Daily:** a 10-minute call. A bug Sadik finds is posted with the request and response copied in.
- **Fallbacks:** hub down means the mock; phone off the network means `adb reverse`; stage image missing means a placeholder; claims missing means not measured.

## 7. Decisions needed

1. Hub token value, and the laptop IP or hotspot name for the venue.
2. Decided: Supabase is used as the cloud profile (section 8); the laptop hub stays the primary demo path.
3. Will Nikhil or Sadik write 10 test-only pages for the golden set?
4. Sadik confirms the field names in section 3.2 on 3 December; after that they only grow.

## 8. Supabase cloud sync (decision: use it)

Supabase suits phone-to-web sync: it gives hosted Postgres, change feeds (Realtime), file Storage and Auth without a server of our own. Use it as a second backend profile next to the laptop hub. Keep the hub as the primary demo path, because venue internet is not guaranteed. Check the free-tier limits and project pausing on the day before the finals; I have not verified the current limits.

| Profile | Phone writes to | Web reads from | Live updates | Needs |
| --- | --- | --- | --- | --- |
| Hub | Hub REST /v0 | Hub REST and event stream | Server-sent events | Same network, hotspot, or `adb reverse` |
| Cloud | Supabase | Supabase | Realtime | Internet on phone and laptop |

Demo story for the jury: scan in airplane mode, switch the internet on, the outbox syncs, the node appears on the web graph. If the internet fails, the same demo runs on the hub profile.

### 8.1 Tables (mirror the contract, no second data model)

| Table or bucket | Columns |
| --- | --- |
| entries | id (uuid, key), owner (uuid), type, title, body, fields (jsonb), tags (text\[\]), source, status, risk\_tier, confidence, flags (jsonb), links (jsonb), due\_at, done, crop\_ref, created\_at, updated\_at, revision (int) |
| runs | run\_id (key), entry\_id, started\_at, mode, total\_ms, steps (jsonb), decision (jsonb): the Trace as is |
| claims | id (key), claim, mode, status, test\_ref, last\_pass\_at, evidence (jsonb) |
| metrics | one row: as\_of, payload (jsonb) |
| Storage bucket `crops` (private) | `{owner}/{entry_id}/{name}.jpg`, uploaded only when the user opts in |

**Contract change (add-only):** Entry gets an optional `links` list: `[{"target_id": "uuid", "kind": "related", "weight": 0.8}]`. The phone engine computes it (shared tags, same person, text similarity). Then neither the hub nor Supabase has to compute a graph: nodes are entries and edges are their links. GET /v0/graph assembles the response from entries and links; the cloud profile does the same in the browser.

### 8.2 Rules

- **Revision check in the database:** a Postgres function `upsert_entry(p jsonb)` writes only when the revision is higher and otherwise returns the current row (the same rule as the hub's 409).
- **Confirm in the database:** a function `confirm_entry(id, action, edits, choose, acknowledged_crop)` enforces the hub's safety rules: a high-risk entry needs `acknowledged_crop`, a sum\_mismatch needs `choose.sum`.
- **Auth and RLS:** one demo account in Supabase Auth, signed in on the phone and in the web app. Row Level Security on every table: owner equals auth.uid(). Claims and metrics are readable by that account and written only by the laptop script with the service key.
- **Keys:** phone and web use only the public (anon) key. The service key stays on Husamuddin's laptop, outside every repo, app and web bundle.
- **Privacy defaults:** tablet and khata entries do not sync unless the opt-in in Settings is on. Crops upload only on opt-in. Raw photos never upload.
- **Offline:** nothing changes on the phone; the outbox retries with backoff.

### 8.3 Web: one interface, two sources

The web app defines a `DataSource` interface: getCapabilities, listEntries, getEntry, confirmEntry, getGraph, listRuns, getTrace, getImage, getClaims, getMetrics, getSyncStatus, subscribe(onEvent). Two implementations: `HubSource` (REST and event stream, section 3) and `CloudSource` (supabase-js). Screens never know which one is active.

| Cloud behaviour | Detail |
| --- | --- |
| Capabilities | A fixed object with mode cloud and the features that apply. |
| Live events | Realtime INSERT on entries becomes entry.created, UPDATE becomes entry.updated, INSERT on runs becomes run.completed. There are no step events in cloud mode, so the Agent Theatre plays the stored trace at the chosen speed. |
| Stage images | Signed URLs from the crops bucket; a missing file shows the placeholder. |
| Confirm | Calls the confirm\_entry function. |
| Fallback | If Realtime is unavailable, poll entries every 3 seconds. |

### 8.4 Work and dates

| Date | Husamuddin | Sadik |
| --- | --- | --- |
| 3 to 4 Dec | Create the project; write tables, RLS and the two functions as one SQL migration in `/contract/supabase`; seed it with the fixtures; share the project URL and public key with Sadik. | Build the `DataSource` interface and HubSource first. |
| 5 to 6 Dec | Phone sync client with supabase\_flutter: outbox to upsert\_entry, opt-in crop upload. Script that loads golden results into claims and metrics. | Continue the screens on HubSource. |
| 7 Dec | RLS test: a second account must not see any row. | CloudSource against the seeded project. |
| 8 Dec | End-to-end cloud test: phone to Supabase to web in under 3 seconds. | Cloud profile in the Connection screen; Realtime and polling fallback. |

Time cost: about one day for Sadik and one day for Husamuddin. If either is behind on 8 December, drop Realtime and keep polling; the cloud profile still works.
