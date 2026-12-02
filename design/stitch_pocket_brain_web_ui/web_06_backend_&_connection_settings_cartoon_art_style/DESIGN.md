---
name: Neo-Comic Playbook
colors:
  surface: '#fcf8ff'
  surface-dim: '#dad6ff'
  surface-bright: '#fcf8ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f6f2ff'
  surface-container: '#efebff'
  surface-container-high: '#e9e5ff'
  surface-container-highest: '#e3dfff'
  on-surface: '#181445'
  on-surface-variant: '#3b4a40'
  inverse-surface: '#2d2a5b'
  inverse-on-surface: '#f3eeff'
  outline: '#6b7b6f'
  outline-variant: '#bacbbd'
  surface-tint: '#006d43'
  primary: '#006d43'
  on-primary: '#ffffff'
  primary-container: '#10e896'
  on-primary-container: '#00633d'
  inverse-primary: '#00e292'
  secondary: '#8127cf'
  on-secondary: '#ffffff'
  secondary-container: '#9c48ea'
  on-secondary-container: '#fffbff'
  tertiary: '#b31f56'
  on-tertiary: '#ffffff'
  tertiary-container: '#ffb9c7'
  on-tertiary-container: '#a7134d'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#51ffad'
  primary-fixed-dim: '#00e292'
  on-primary-fixed: '#002111'
  on-primary-fixed-variant: '#005232'
  secondary-fixed: '#f0dbff'
  secondary-fixed-dim: '#ddb7ff'
  on-secondary-fixed: '#2c0051'
  on-secondary-fixed-variant: '#6900b3'
  tertiary-fixed: '#ffd9df'
  tertiary-fixed-dim: '#ffb1c1'
  on-tertiary-fixed: '#3f0018'
  on-tertiary-fixed-variant: '#8f003f'
  background: '#fcf8ff'
  on-background: '#181445'
  surface-variant: '#e3dfff'
  canvas-cream: '#fffdf5'
  canvas-tint: '#f4f0ea'
  ink-black: '#1e1b4b'
  electric-lime: '#10e896'
  electric-violet: '#a855f7'
  sunny-marigold: '#fbbf24'
  bubblegum-pink: '#ff5c8d'
  sky-pop: '#38bdf8'
typography:
  display-hero:
    fontFamily: Bricolage Grotesque
    fontSize: 44px
    fontWeight: '800'
    lineHeight: 52px
    letterSpacing: -0.03em
  display-hero-mobile:
    fontFamily: Bricolage Grotesque
    fontSize: 34px
    fontWeight: '800'
    lineHeight: 42px
    letterSpacing: -0.02em
  headline-xl:
    fontFamily: Bricolage Grotesque
    fontSize: 32px
    fontWeight: '800'
    lineHeight: 38px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Bricolage Grotesque
    fontSize: 24px
    fontWeight: '700'
    lineHeight: 30px
    letterSpacing: -0.01em
  headline-md:
    fontFamily: Bricolage Grotesque
    fontSize: 20px
    fontWeight: '700'
    lineHeight: 26px
    letterSpacing: 0em
  headline-sm:
    fontFamily: Bricolage Grotesque
    fontSize: 16px
    fontWeight: '700'
    lineHeight: 22px
    letterSpacing: 0.01em
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '500'
    lineHeight: 24px
  body-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '500'
    lineHeight: 20px
  body-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
  label-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '800'
    lineHeight: 18px
    letterSpacing: 0.02em
  label-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '800'
    lineHeight: 16px
    letterSpacing: 0.03em
  label-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 10px
    fontWeight: '800'
    lineHeight: 14px
    letterSpacing: 0.05em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  gutter-desktop: 1.5rem
  margin: 1.25rem
  margin-desktop: 2rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style

This design system establishes a high-spirited, tactile comic-illustrated interface built around neo-brutalist cartoon principles. Rejecting sterile glass minimalism and generic tech-dark tropes, the system celebrates tangible kinetic energy, bold inking, saturated candy tones, and expressive visual punch. It channels the playful utility of modern gamified apps and animated indie zines.

### Aesthetic Direction: Comic Neo-Brutalism
- **Chunky Ink Outlines:** Crisp structural contours (2px to 3px solid borders) ground all elements with physical, printed permanence.
- **Physical Hard Drops:** 100% opaque, unblurred directional drop shadows produce immediate tactile lift and responsive "pressable" button mechanics.
- **Vibrant Candy Palette:** Hyper-saturated focal tones contrast against bright cream or deep comic ink canvases, transforming organizational tasks into playful game interactions.
- **Sticker Badges & Doodle Accents:** Interfaces leverage pill tags, dynamic tilted chips, and expressive character flourishes to maintain an approachable, friendly hand-crafted aura.

### Audience & Mood
Engineered for creative thinkers, visual organizers, and digital natives who thrive on visual excitement and tactile feedback. The emotional resonance is energetic, welcoming, dependable, and irresistibly interactive.

## Colors

The color architecture is built on punchy candy pop chromatics tethered by deep navy-ink lines (`#1e1b4b`) and a warm sunny cream base (`#fffdf5`). High saturation defines every functional state, maximizing instant categorical recognition.

### Key Semantic Mappings
- **Primary (`#10e896` - Electric Lime / Neon Mint):** Drives primary actions, validation, and the "Ideas" taxonomy.
- **Secondary (`#a855f7` - Electric Violet / Candy Purple):** Controls secondary flows, focal highlights, and the "Tasks" category.
- **Tertiary (`#ff5c8d` - Bubblegum Pink):** Powers accent highlights, destructive warnings, urgency banners, and the "Things" category.
- **Neutral (`#1e1b4b` - Deep Ink Navy):** Structural line ink, high-contrast headline text, and tactile hard shadows.

### Categorical Token Set
- **Ideas:** Electric Lime (`#10e896`)
- **Tasks:** Electric Violet (`#a855f7`)
- **People:** Sunny Marigold (`#fbbf24`)
- **Things:** Bubblegum Pink (`#ff5c8d`)
- **System / Auxiliary:** Sky Pop (`#38bdf8`)

## Typography

The typographic system pairs an expressive, comic-style display typeface with a bubbly, approachable sans-serif body.

- **Headings (`Bricolage Grotesque`):** Provides punchy, high-personality titles with tight tracking, comic heft, and dynamic visual snap. Large headlines carry weight without sacrificing legibility.
- **Body & Data (`Plus Jakarta Sans`):** Delivers clean, humanist readability with soft terminals that harmoniously echo rounded pill tags and cartoon cards.
- **Labels & Micro-Badges (`Plus Jakarta Sans` ExtraBold / 800):** Applied across stickers, chips, and button labels with generous letter spacing to evoke toy badge prints.

## Layout & Spacing

The layout operates on a flexible fluid grid constrained by safe mobile gutters and responsive multi-column expansion on wider canvases.

### Rhythm & Alignment
- **Base Grid:** All components adhere to an 8px rhythmic grid with a 4px half-step for micro-spacers and badge padding.
- **Gutters & Canvas Margins:** On mobile, margins sit at `1.25rem` (20px) to safeguard tactile button taps and edge swipes. Above 768px, margins scale to `2rem` (32px) and gutters to `1.5rem` (24px).
- **Safe Capture Dock Offset:** Scroll views feature a dedicated `5.5rem` (88px) bottom clearance buffer to prevent floating capture controls from occluding primary content cards.

## Elevation & Depth

Visual depth abandons gaussian atmospheric blurs and diffuse shadows entirely. Elevation is communicated through **directional hard drop shadows and structural ink outlines**.

### The Hard Drop Shadow Scale
Every floating layer projects a crisp, 100% solid drop shadow tinted with Deep Ink Navy (`#1e1b4b`):

- **Flat / Canvas (Elevation 0):** Zero shadow. Structural 2.5px solid ink border separates adjacent panels.
- **Resting Interactive / Cards (Elevation 1):** `box-shadow: 3px 3px 0px #1e1b4b`. Bounded by a 2.5px border.
- **Raised / Promoted Buttons (Elevation 2):** `box-shadow: 4px 4px 0px #1e1b4b`.
- **Floating Modals & Capture Dock (Elevation 3):** `box-shadow: 6px 6px 0px #1e1b4b`.

### Kinetic Interaction Principle
When buttons or interactive cards enter `:active` (pressed) states, they physically translate `2px` to `3px` downward-right (`transform: translate(3px, 3px)`), collapsing their hard drop shadow to `0px 0px 0px #1e1b4b`. This delivers an instant, satisfying physical compression.

## Shapes

The design system employs a friendly, chunky geometry:

- **Cards & Dialogs:** 16px radius (`rounded-lg`), pairing soft curved corners with unapologetic 2.5px ink outlines.
- **Buttons & Small Containers:** 8px to 12px radius (`rounded` / `rounded-md`) for punchy, squishy hand-held controls.
- **Pills, Chips & Avatars:** Fully rounded pill shapes (`9999px`), transforming categorical tags into bright candy stickers.

## Components

### Buttons
- **Primary CTA:** Filled with Electric Lime (`#10e896`) or Candy Violet (`#a855f7`), encapsulated by a 2.5px solid border in `#1e1b4b`, featuring an elevation-2 hard drop shadow (`4px 4px 0px #1e1b4b`). Typography is bold and uppercase (`label-lg`).
- **Secondary / Ghost:** Cream backdrop (`#fffdf5`) with a 2.5px ink border and a 3px hard drop shadow.
- **Active Behavior:** Translates `translate(3px, 3px)` on press with zeroed shadow.

### Cards
- **Base Card:** Cream or white background (`#ffffff` / `#fffdf5`), 2.5px solid outline in `#1e1b4b`, 16px corner radius, and 3px or 4px solid hard shadow.
- **Categorical Accent Cards:** Incorporate a 6px thick top border or a chunky rounded indicator pill at the top-left color-coded to Ideas (Lime), Tasks (Violet), People (Marigold), or Things (Pink).

### Chips & Sticker Badges
- **Sticker Badges:** Rounded-full (`9999px`) tags with 2px ink borders, 2px hard drops (`2px 2px 0px #1e1b4b`), and saturated fills. Micro-badges occasionally sport a playful 2-degree rotational tilt (`transform: rotate(-2deg)`).
- **Selectable Filter Chips:** Unselected chips feature a white fill with ink borders; selected chips pop with bright category color fills and an inverted dark label.

### Input Fields & Controls
- **Text Inputs:** Height 48px, background `#ffffff`, border 2.5px solid `#1e1b4b`, radius 12px. Focus state adds an immediate neon yellow or mint hard outline highlight (`box-shadow: 3px 3px 0px #10e896`).
- **Checkboxes & Radios:** Chunky 22px boxes with 2px solid ink lines. Checked state delivers a bold pop color fill (e.g., Electric Lime) with an oversized black cartoon checkmark icon.

### Radial Capture Dock
- A circular bottom launcher (`56px x 56px`) with a 3px ink border, filled with Electric Lime or Sunny Marigold, casting a `4px 4px 0px #1e1b4b` shadow. Expanding triggers deploy bouncy satellite bubble buttons along a semicircular arc for Ideas, Tasks, People, and Things.