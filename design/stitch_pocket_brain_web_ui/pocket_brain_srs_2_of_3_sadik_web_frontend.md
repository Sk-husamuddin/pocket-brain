# Pocket Brain SRS 2 of 3: Sadik

**Role:** Web frontend (Agent Theatre, graph, Glass Box viewer, judge dashboard) Version: 0.1, 2 December 2026. Status: living document (scope is not locked; the contract is versioned and add-only).

## 1. Introduction

### 1.1 Purpose

This document specifies the web application Sadik builds for Pocket Brain. It runs first against a **mock server**, then against the real backend with no change to the screens.

### 1.2 Product context

Pocket Brain is an offline-first Android second brain. The phone turns photos, voice and text into structured entries and syncs them to a cloud vault. The web app is the **showcase side**: it shows the user's knowledge graph, lets judges see every internal step of the system, and gives the team a live view during the demo.

### 1.3 Scope

In scope: all web screens, their states, the mock-server integration, web end-to-end tests. Out of scope: backend, sync, agents and the mobile engine (Husamuddin); mobile UI design and screens (Nikhil).

### 1.4 Definitions

- **Contract v0:** the versioned data formats and API owned by Husamuddin, published in the repo `/contract` folder.
- **Capabilities:** a list returned by the backend saying which features exist; the web app shows or hides features from it.
- **Agent trace:** the ordered list of steps (preprocess, ocr, route, extract, validate, decide, act) for one entry, with confidence and timing.
- **Glass Box:** the mode that exposes every internal step, including image preprocessing, to a judge.

## 2. Overall description

### 2.1 Environment

Modern desktop browser (Chrome on a laptop and a projector); responsive down to a tablet. Framework is Sadik's choice; recommended is a component framework with a canvas or WebGL graph library. The app must also run without internet using the mock server on the laptop.

### 2.2 Constraints

- Talk to the backend only through the contract; never read the database directly.
- Never assume a feature exists: read capabilities first and hide what is missing.
- Treat unknown fields in responses as harmless (add-only contract).
- Cap graph nodes drawn at once (suggested 300) and degrade gracefully beyond that.
- Respect reduced-motion settings.

### 2.3 Dependencies

- Husamuddin delivers the contract, the mock server and fixtures by 3 December.
- Nikhil's design kit (colours, type, spacing) is reused so web and phone look like one product.

## 3. Screens and functional requirements

### 3.1 Graph (Knowledge Constellation)

| ID | Requirement | Priority |
| --- | --- | --- |
| WEB-G1 | Render entries as nodes in a constellation, coloured by type: Ideas teal, Tasks violet, People amber, Things coral. | Must |
| WEB-G2 | Draw links between related entries from GET /v0/graph. | Must |
| WEB-G3 | When a new entry arrives on /v0/stream, add its node with a ripple animation. | Must |
| WEB-G4 | Clicking a node opens a side panel with title, body, tags, source, status and crop image. | Must |
| WEB-G5 | Filter by type, tag and date; search by text. | Should |
| WEB-G6 | Cap and cluster nodes when counts are high. | Should |

### 3.2 Agent Theatre

WEB-T1: Show a live timeline of agent runs: each step lights up as it completes, with its name, output, confidence and duration. WEB-T2: Show the decision for each entry (auto-saved, asked for confirmation, sent to cloud assist) and why (risk tier, confidence). WEB-T3: Show the offline or online or hub mode chip, and the count of items waiting to sync. WEB-T4: Replay a past run from stored traces at adjustable speed.

### 3.3 Glass Box viewer

WEB-X1: For one entry, show every stage in order: original photo, cleaned photo, detected text blocks with boxes, block types, extracted fields, validator results, final decision. WEB-X2: Allow side-by-side comparison of two stages (for example original versus cleaned image). WEB-X3: Highlight where confidence was low and where the user corrected a result. WEB-X4: Read data from GET /v0/trace/{entry\_id}; if a stage image is missing, show a labelled placeholder rather than an error.

### 3.4 Judge dashboard

WEB-J1: One screen with the numbers we report: entries handled with zero taps, questions per entry, clashes caught, silent errors, suggestions accepted. WEB-J2: A claims panel listing each claim we make with its offline or online status and last-pass date (data supplied by Husamuddin's claims ledger). WEB-J3: An honest limits panel stating what is online-only, so the demo never overclaims. WEB-J4: A one-click Demo mode that loads fixtures when the network or backend is down.

### 3.5 Entry list and detail

WEB-L1: Table of entries with type, due date, status, source; confirm or edit pending items (high-risk items require the crop to be visible). WEB-L2: Show Markdown preview of the vault file for an entry.

### 3.6 Settings and connection

WEB-S1: Choose backend: mock, laptop hub or cloud; show current capabilities. WEB-S2: Show sync status and last-sync time.

## 4. Interface requirements

- **API calls:** GET /v0/capabilities, /v0/entries?since=, /v0/graph, /v0/trace/{entry\_id}; POST /v0/entries for confirmations; live updates via /v0/stream.
- **Mock server:** the same endpoints with fixtures; switching from mock to real is a base-URL change only.
- **Data shapes:** Entry, Event, AgentTrace, Capabilities as defined in Contract v0. If a shape is missing something needed, ask Husamuddin to add an optional field; never rename or remove.
- **States:** every screen must implement empty, loading, offline, error and populated states.

## 5. Non-functional requirements

- **Performance:** 60 fps graph interaction with up to the node cap; first meaningful screen under 2 seconds on the demo laptop; animate transform and opacity only.
- **Reliability:** the app never crashes on a missing or unknown field; it falls back to Demo mode.
- **Accessibility:** readable contrast on a projector, keyboard navigable, reduced-motion respected.
- **Security and privacy:** no secrets in the front-end bundle; no raw photos shown unless they were uploaded under the user's opt-in; sensitive packs (tablets, khata) hidden unless opted in.
- **Maintainability:** components reusable; types generated from the contract schema.

## 6. Testing

- Unit tests for data mapping from contract types to view models.
- End-to-end tests (Sadik owns): load graph from the mock, receive a stream event and see the node appear, open Glass Box for a fixture entry, switch to Demo mode.
- Visual check on the projector resolution used at the finals.
- Join the integration run every 2 to 3 days with the real backend.

## 7. Milestones

1. **2 to 4 December:** app skeleton, design tokens, graph and entry list on the mock server (the contract and mock arrive on 3 December).
2. **5 to 7 December:** Agent Theatre and Glass Box on fixtures; swap to the real backend for entries and graph.
3. **8 to 9 December:** judge dashboard, Demo mode, polish; integration with the real stream. Feature freeze at the end of 9 December.
4. **10 December:** dress rehearsal on the projector setup, fixes only. Finals are on 11 and 12 December.

Sadik does not build mobile screens: Husamuddin builds the Flutter app from Nikhil’s designs. If Sadik finishes early, the most useful extra work is the Demo mode fixtures and the end-to-end tests.

## 8. Deliverables

1. A deployed or locally runnable web app.
2. Mock-server configuration and fixtures used for tests.
3. End-to-end test suite and a short run guide for the demo laptop.

## 9. Acceptance criteria

- With the mock server only, a judge can open the graph, see a new node ripple in, open Glass Box on an entry and walk every stage.
- Switching to the real backend needs no screen changes.
- Pulling the network triggers Demo mode instead of an error screen.
- No feature appears that capabilities does not list.
