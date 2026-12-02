# Pocket Brain Kickoff Pack: Sadik (web dashboard)

Your source documents are SRS 2 of 3 (your requirements) and the Development Plan (the API you build against). This pack gives you a repo setup, one `AGENTS.md` file and nine prompts to paste, one at a time, into an AI coding agent (Codex, OpenCode, Claude Code, Antigravity or similar).

## 1. Set up (10 minutes)

1. Clone the team repo `pocket-brain` from Husamuddin. You work only in `/web`. If you want an extra copy of the contract, read `/contract`; never edit it.
2. Check that `/design/stitch_pocket_brain_web_ui` and `/docs` hold the Stitch designs, SRS 2 of 3 and the Development Plan as Markdown. If not, ask Husamuddin.
3. Put the text from section 2 in `AGENTS.md` inside `/web`. Codex and OpenCode read `AGENTS.md`; Claude Code reads `CLAUDE.md`, so keep a copy with that name. Check which rules file Antigravity reads and copy it there too.
4. From 3 December Husamuddin's mock server runs with `./run_mock.sh` on port 8001. Until then, build against the endpoint tables in the plan.
5. Paste the prompts in section 3 in order. After each one: run the app and the tests, read the diff, commit. Then paste the next.

**Working tips:** one prompt, one deliverable. Start a new agent session for each prompt; `AGENTS.md` and the documents carry the context. If the API is missing something you need, ask Husamuddin to add an optional field; do not work around it.

## 2. AGENTS.md (paste as is)

```
# Pocket Brain web dashboard: agent instructions (Sadik's track)

Product: Pocket Brain is an offline-first Android second brain. This web dashboard is the showcase side: a knowledge graph of the user's entries, an Agent Theatre that shows every pipeline step live, a Glass Box viewer for one scan, a Judge Dashboard with measured claims, an entry vault with confirm flow, and a backend connection screen. Finals: 11 and 12 December 2026, shown on a projector.

Read first: docs/Development Plan.md (API = section 3, web = section 5, Supabase = section 8) and docs/SRS 2 (my requirements). Visual reference: /design/stitch_pocket_brain_web_ui (screen.png, code.html, DESIGN.md per screen).

My scope: /web only. Never edit /contract. If the API needs a change, tell me so I can ask Husamuddin.

Stack: Vite, React 18, TypeScript, Tailwind (installed as a build dependency, tokens from DESIGN.md), TanStack Query, Zustand, Cytoscape.js or react-force-graph for the graph, @fontsource for fonts, Playwright for end-to-end tests, supabase-js for the cloud profile. Verify current package versions when installing.

Rules:
1. All data goes through one DataSource interface with two implementations: HubSource (REST plus server-sent events) and CloudSource (supabase-js). Components never call fetch or supabase directly.
2. Types are generated from /contract/openapi.yaml. Ignore unknown fields. The contract is add-only.
3. Never put data or numbers in components. The Judge Dashboard shows only values from /claims and /metrics; a null value shows "not measured".
4. Show a feature only when /capabilities says it is true.
5. Every screen has empty, loading, offline, error and populated states.
6. No CDN links and no remote images. Fonts and images are bundled. A missing stage image shows a labelled placeholder, never an error screen.
7. A high-risk entry cannot be confirmed until its crop image has been shown; send acknowledged_crop true. An entry with a sum_mismatch flag needs choose.sum (written or computed). Never auto-correct a sum.
8. Graph capped at 300 nodes. Animate transform and opacity only. Respect reduced motion.
9. The Stitch designs are a visual reference. Do not copy their invented text or numbers, and remove the label "Sadik's Web Frontend".
10. No secrets in the repo. Only public keys in a git-ignored .env (VITE_API_BASE, VITE_API_TOKEN, VITE_SUPABASE_URL, VITE_SUPABASE_ANON_KEY).
11. Small commits. Run the tests before saying a task is done. If two documents disagree or something is unclear, ask me instead of guessing.

Commands: npm run dev, npm run build, npm test, npx playwright test, npm run gen:types (openapi-typescript from ../contract/openapi.yaml).

Done means: the screen works against the mock server on port 8001, all states exist, the Playwright test for it passes, and it looks right at 1920 x 1080 and 1280 x 720.
```

## 3. Prompts

### S1. Scaffold (3 December)

```
Read AGENTS.md. Create the app in /web with Vite, React 18 and TypeScript. Install Tailwind as a build dependency and put the colours, fonts, radii and hard shadows from /design/stitch_pocket_brain_web_ui/*/DESIGN.md into tailwind.config. Self-host Bricolage Grotesque and Plus Jakarta Sans with @fontsource. Add the type generation script. Build the app shell: header with six tabs (Knowledge Constellation, Agent Theatre, Glass Box Viewer, Judge Dashboard, Entry Vault and List, Backend and Connection), a backend selector (Hub, Mock, Cloud) stored in Zustand, and status chips. Reusable components: Chip, Card, StatBlock, StageStepper, Drawer. Routes for all six screens with placeholder content.
```

### S2. Data layer

```
Read docs/Development Plan.md sections 3 and 8.3. Build /web/src/api: the DataSource interface (getCapabilities, listEntries, getEntry, confirmEntry, getGraph, listRuns, getTrace, getImage, getClaims, getMetrics, getSyncStatus, subscribe), HubSource using fetch with the X-PB-Token header, a single EventSource with automatic reconnect, ?token on the stream URL, Last-Event-ID resume and a connection state, and one error type built from the error body. Add TanStack Query hooks per call. Stream events must patch or invalidate cached data. Add a capabilities store and the connection chip. Test against the mock server on port 8001.
```

### S3. Backend and Connection screen, with Demo mode

```
Build the Backend and Connection screen from /design/stitch_pocket_brain_web_ui/web_06*/screen.png. Profiles with their URLs, a health ping, the capabilities matrix from /capabilities, a request and event log, Sync now, Switch to mock. Add Demo mode: when the hub is unreachable, or when I press Simulate offline, switch to the mock URL automatically and show a Demo mode badge. No invented values: everything comes from the API.
```

### S4. Knowledge Constellation

```
Build the Knowledge Constellation screen from web_01*/screen.png. Graph from getGraph, 300 node cap, colour by node group (ideas, tasks, people, things), a ripple when entry.created arrives, filters by type and tag, search through q, and a side panel loaded from getEntry showing title, body, tags, flags, links and the crop image when available. Open Glass Box Trace from the panel. All states.
```

### S5. Entry Vault and List (no design exists; build it in the same style)

```
There is no Stitch design for the Entry Vault and List screen. Build it in the same style from SRS 2 requirements WEB-L1 and WEB-L2: a table (type, title, due date, status, source, risk tier) with filters and search, and a right drawer with the entry, the Markdown preview from /entries/{id}/markdown, and the confirm flow. In the confirm flow show the crop first, enable Confirm only after it was shown, send acknowledged_crop true, and for a sum_mismatch force a choice between the written and the computed total. Never auto-correct.
```

### S6. Agent Theatre and Glass Box

```
Build the Agent Theatre from web_02*/screen.png and the Glass Box Viewer from web_03*/screen.png. Theatre: run list from listRuns, steps from getTrace, live updates from run.step and run.completed, replay at 0.5x, 1x, 2x and instant from the stored trace, and the decision with its reason codes. Glass Box: entry picker, stage stepper, original versus cleaned image side by side (placeholder when an image is missing), and the extracted-fields table with validator results. Show the flagged sum mismatch as a question for the user, not as a correction. No invented numbers or text.
```

### S7. Judge Dashboard

```
Build the Judge Dashboard from web_04*/screen.png using only getClaims and getMetrics. Every number comes from the response; null shows "not measured"; a claim with status not_run shows "not tested"; only status pass shows as passed. Show the sample size and the device next to each number. The Honest limits panel lists claims by mode (offline or online) from the ledger. In mock mode show a SAMPLE DATA badge. Remove every number and text that is not in the API.
```

### S8. Cloud profile (after Husamuddin shares the Supabase URL and public key, about 7 December)

```
Read docs/Development Plan.md section 8. Add CloudSource implementing the same DataSource interface with supabase-js: sign in with the demo account, read entries, runs, claims and metrics, build the graph from entries and their links, signed URLs from the crops bucket for images, confirm through the confirm_entry function, and Realtime subscriptions mapped to entry.created, entry.updated and run.completed. If Realtime is unavailable, poll entries every 3 seconds. Capabilities in cloud mode are a fixed object. Add the Cloud profile to the Connection screen.
```

### S9. Tests and polish (8 to 9 December)

```
Add Playwright tests against the mock server: graph loads and shows nodes; a scripted stream event adds a node; Glass Box for a fixture entry shows every stage and a placeholder for a missing image; the Judge Dashboard shows "not measured" for null metrics; confirm stays disabled until the crop was shown; an unreachable hub switches to Demo mode. Check the layout at 1920 x 1080 and 1280 x 720 and fix overflow. Fix anything the tests find.
```

## 4. Dates

| Date | Prompts |
| --- | --- |
| 3 Dec | S1, S2; confirm the field names in the plan with Husamuddin |
| 4 Dec | S3, S4 |
| 5 Dec | S5; integration 1 on the real hub |
| 6 Dec | S6 (Theatre) |
| 7 Dec | S6 (Glass Box); S8 starts; integration 2 |
| 8 Dec | S7, S8 finished |
| 9 Dec | S9; feature freeze at the end of the day |
| 10 Dec | Rehearsal at projector resolution; fixes only |
