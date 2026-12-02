# Pocket Brain SRS 3 of 3: Nikhil

**Role:** Mobile UI design: design kit, every screen with every state, and a clickable prototype Version: 0.1, 2 December 2026. Status: living document (scope is not locked; the engine interface is versioned and add-only).

## 1. Introduction

### 1.1 Purpose

This document specifies what Nikhil delivers for the Pocket Brain mobile app: the complete design of every screen and state. Nikhil does not write code. Husamuddin builds the Flutter screens from these designs on a **mock engine** with fake data so the app is demoable early, then swaps in the real engine behind the same interface.

### 1.2 Product context

Pocket Brain is an offline-first Android app. A photo, voice note or text becomes a structured entry (to-do, idea, schedule, tablet reminder, khata line, math, place, recognised thing). Most work happens on the phone; when online it syncs to a cloud vault. Test and demo phone: Samsung Galaxy M15 (8 GB RAM). Android is primary; iOS is a later extension.

### 1.3 Scope

In scope: the design kit, every screen with every state, animation assets, a clickable prototype, and feel-testing on the M15.

Out of scope: all Flutter code, OCR, router, database, reminders, sync, agents and backend (Husamuddin); web app (Sadik).

### 1.4 Definitions

- **UI layer:** screens, animations and states; it never contains business logic.
- **Engine layer:** the real pipeline, database and alarms (Husamuddin).
- **BrainEngine:** the Dart interface between the two layers.
- **MockBrainEngine:** a fake implementation returning fixture data with realistic delays.
- **Design kit:** colours, typography, spacing and reusable components.

## 2. Overall description

### 2.1 Who builds what

Nikhil does not know Flutter, so the work splits by skill:

- **Nikhil:** designs every screen and state and hands over the design package (section 6) in the order Husamuddin needs it.
- **Husamuddin:** builds the Flutter screens from those designs on the mock engine, then swaps in the real engine.

### 2.2 Constraints

- Dark, glassy, non-traditional look, never laggy on the M15.
- Animate transform and opacity only; no heavy blur; limited moving particles.
- Heavy work runs in background isolates owned by the engine, so UI code must never block.
- The UI talks only to BrainEngine; it never touches the database, files or network directly.
- Do not build the backend. Nikhil owns the designs, not the engine or the Flutter code.

## 3. Screen requirements

Every screen needs these states designed and built: **empty, loading, offline, online, error, confirm** (where relevant).

| ID | Screen | Requirement | Priority |
| --- | --- | --- | --- |
| UI-01 | Home | Breathing brain orb with an orbiting particle, floating suggestion cards, a radial capture dock (mic, camera, keyboard) in place of tabs, and an Offline/Online chip with a count such as 3 waiting to sync. | Must |
| UI-02 | Scan | Camera view with a laser sweep, coloured block brackets over detected blocks, and a bottom sheet showing saved versus needs-you items, labelled read on device. | Must |
| UI-03 | Confirm | For medium and high-risk items, show the photo crop beside the extracted fields; the user edits and confirms. Tablets and money always use this screen. | Must |
| UI-04 | Text and voice capture | Quick text box, mic button, read-back and confirm for numbers, money and tablets. | Must |
| UI-05 | Graph | Constellation coloured by type (Ideas teal, Tasks violet, People amber, Things coral) with a ripple when a new node arrives; tap a node to open it. | Must |
| UI-06 | Entry detail | Title, body, tags, source, due date, crop image, done and snooze actions. | Must |
| UI-07 | Reminders | Upcoming list, done and snooze, and a state for permission needed (exact alarms, battery optimisation). | Must |
| UI-08 | Glass Box | Step-by-step view of one scan: original, cleaned image, text boxes, block types, decision, with timings. Judges can read every step on the phone. | Should |
| UI-09 | Where am I | One-shot location with accuracy radius, nearest place, offline map pack, You are here marker, Save this place, and a clearly labelled Demo location toggle. | Should |
| UI-10 | What is this (Pokedex-lite) | Photo to recognised item card; teach a new item with one photo. | Could |
| UI-11 | Math pad | Expression input with result and a flag when a written total is wrong. | Should |
| UI-12 | Khata | Customer list with balances and overdue digest; confirm every amount. | Could |
| UI-13 | Ask your brain | Question box answered from stored entries, with sources. | Could |
| UI-14 | Settings | Sync now, privacy opt-ins for tablets and khata, mode chip, reduced-motion, language. | Must |

Safety wording: tablet reminders are a reminder helper and not medical advice; the UI never presents a guessed dose and never identifies medicines, mushrooms or berries by looks.

## 4. Engine interface the UI uses (BrainEngine)

The UI may call only these methods (Husamuddin owns the final signatures in Contract v0):

- watchEntries (stream)
- scan(image) returning blocks with type, text, confidence and risk tier
- captureText(text), captureVoice()
- confirm(entry\_id, edits), snooze(entry\_id)
- whereAmI()
- syncStatus (stream), syncNow()
- traceFor(entry\_id)
- capabilities (which screens or features to show)

Rules:

- Show or hide screens from capabilities; never assume a feature exists.
- Ignore unknown fields; the contract is add-only.
- The mock returns the same shapes with fixture data and 300 to 1500 ms delays so loading states are real.

## 5. Non-functional requirements

- **Performance:** 16 ms per frame (8 ms on a 120 Hz device); verify in Flutter profile mode on the M15, not an emulator.
- **Animation:** use Rive or Lottie for the orb; RepaintBoundary around animated parts; cap graph nodes drawn at once; reduce particles under load.
- **Reduced motion:** honour the system setting by swapping animations for static states.
- **Accessibility:** readable contrast, touch targets at least 48 dp, text scales with system font size.
- **Language:** English first; strings externalised so Telugu or Hindi can be added later.
- **Offline:** every screen must be usable in airplane mode; no screen waits on the network.
- **Platform:** Android first; avoid Android-only assumptions in UI code so iOS stays possible later.

## 6. Design package to hand over

A picture is not enough. Nikhil delivers:

1. **Design kit:** colour tokens, type scale, spacing, corner radii, elevation or glow rules.
2. **Reusable components:** buttons, cards, chips, bottom sheets, dock, orb, node, toast.
3. **Every state** of every screen in section 3 (empty, loading, offline, online, error, confirm).
4. **Animation notes** with file assets (Rive or Lottie), durations and easing.
5. **Clickable prototype** (Figma, or Stitch as a visual reference).
6. **Performance rules for the M15:** no heavy blur, limited particles, max animated layers per screen.

## 7. Testing

- Run the app with the mock engine and walk every screen and every state.
- Profile on the M15: frame times for Home, Scan and Graph; note any jank with a screen recording.
- Check offline behaviour with airplane mode on.
- Report how the app **feels** on the M15 (speed and animations) to Husamuddin before each integration.
- Join integration every 2 to 3 days to swap the mock for the real engine screen by screen.

## 8. Milestones

1. **2 to 3 December:** design kit, components and prototype for Home, Scan, Confirm and Reminders. These are built first, so hand them over by the end of 3 December.
2. **4 to 5 December:** text and voice capture, Graph, Entry detail and Settings, with all states. Hand over by the end of 5 December.
3. **6 to 8 December:** Glass Box, Where am I and Math pad, plus the Rive or Lottie animation assets. The Could screens (Pokedex-lite, Khata, Ask your brain) are designed only if time is left.
4. **9 to 10 December:** design frozen. Feel-test every build on the M15 and report problems to Husamuddin. Finals are on 11 and 12 December.

## 9. Deliverables

1. Design kit and prototype, handed over in the order in section 8.
2. Every screen with every state, plus animation assets in a form Husamuddin can drop into Flutter.
3. Feel-test notes and a screen recording from the M15 after each build.

## 10. Acceptance criteria

- The whole app can be demoed with no backend and no engine, using only the mock.
- Replacing the mock with the real engine needs no screen rewrites.
- Home, Scan and Graph hold 60 fps on the M15 in profile mode.
- Every screen shows a correct empty, loading, offline and error state.
- No screen shows a feature that capabilities does not list.
