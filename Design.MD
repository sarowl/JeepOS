---
name: "MetroPulse"
description: "High-legibility urban bus ticketing and commuter pass design system with Signage Sharp geometry and Friendly Cerulean color on crisp white."
---

## Overview

MetroPulse is a mobile city transit and commuter pass application built for fast, one-handed use at sunlit bus stops. Its aesthetic pairs **Signage Sharp** structural clarity—crisp 1.5px borders, tight 8px card radii, and flat tonal surfaces—with **Friendly Cerulean** approachable blue wayfinding colors on a pure white background. Every screen prioritizes calm, instant legibility of route stops, kilometer distances, and fare calculations over decorative chrome.

## Colors

The palette uses a calm, approachable cerulean blue primary (`#286199` / `#1F5082`) for primary actions, active route indicators, and operator branding, paired with a warm apricot-amber secondary (`#9A4601` / `#DA7635`) for destination pins, alerts, and express badges. Surfaces retain a pure white background (`#FFFFFF` canvas and cards) with clean neutral containers so text remains friendly and legible outdoors.

- **Primary:** Friendly cerulean blue for primary CTAs, active route lines, and operator headers.
- **Secondary / Accent:** Warm apricot-amber for destination pins, express route tags, and live fare highlights.
- **Surfaces:** Pure white background and clean neutral containers separated by crisp structural outlines.

```yaml
colors:
  primary: "#286199"
  on-primary: "#FFFFFF"
  primary-container: "#1F5082"
  on-primary-container: "#FFFFFF"
  primary-tint: "#EAF1FF"
  on-primary-tint: "#003259"
  secondary: "#9A4601"
  on-secondary: "#FFFFFF"
  secondary-container: "#FFEDE5"
  on-secondary-container: "#532200"
  accent: "#DA7635"
  on-accent: "#181C20"
  success: "#146C2E"
  on-success: "#FFFFFF"
  success-container: "#E6F4EA"
  on-success-container: "#0D4D1F"
  error: "#BA1A1A"
  on-error: "#FFFFFF"
  error-container: "#FFDAD5"
  on-error-container: "#930009"
  background: "#FFFFFF"
  on-background: "#181C20"
  surface: "#FFFFFF"
  surface-container-lowest: "#FFFFFF"
  surface-container-low: "#F6F7F9"
  surface-container: "#EEF0F4"
  surface-container-high: "#E6E8ED"
  on-surface: "#181C20"
  on-surface-variant: "#434750"
  outline: "#6A6F78"
  outline-variant: "#D0D4DC"
  inverse-surface: "#2D3135"
  inverse-on-surface: "#EEF1F6"
```

## Typography

MetroPulse pairs **Bricolage Grotesque** for expressive, wayfinding-inspired headlines with **Spline Sans** for compact, legible mobile UI copy and **Fragment Mono** for tabular kilometer distances, route numbers, and fare amounts.

```yaml
typography:
  display-lg:
    fontFamily: "Bricolage Grotesque"
    fontSize: 40px
    fontWeight: 700
    lineHeight: 44px
    letterSpacing: -0.75px
  display-lg-mobile:
    fontFamily: "Bricolage Grotesque"
    fontSize: 32px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.5px
  headline-lg:
    fontFamily: "Bricolage Grotesque"
    fontSize: 34px
    fontWeight: 700
    lineHeight: 40px
    letterSpacing: -0.5px
  headline-lg-mobile:
    fontFamily: "Bricolage Grotesque"
    fontSize: 26px
    fontWeight: 700
    lineHeight: 32px
    letterSpacing: -0.25px
  headline-md:
    fontFamily: "Bricolage Grotesque"
    fontSize: 22px
    fontWeight: 600
    lineHeight: 28px
    letterSpacing: -0.2px
  title-lg:
    fontFamily: "Spline Sans"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0px
  title-md:
    fontFamily: "Spline Sans"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Spline Sans"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
  body-md:
    fontFamily: "Spline Sans"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Spline Sans"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Spline Sans"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.2px
  label-sm:
    fontFamily: "Spline Sans"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 14px
    letterSpacing: 0.3px
  mono-lg:
    fontFamily: "Fragment Mono"
    fontSize: 20px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: -0.2px
  mono-md:
    fontFamily: "Fragment Mono"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 18px
    letterSpacing: 0px
  mono-sm:
    fontFamily: "Fragment Mono"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 16px
    letterSpacing: 0px
```

## Layout & Spacing

Mobile screens use a single-column fluid grid (`390px` target viewport) with `16px` horizontal page margins and a strict `4px` / `8px` spacing scale. Related controls inside cards are spaced by `12px` (`gutter-md` / `gutter-sm`), while major sections are separated by `20px`–`24px`.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-12: 12px
  gutter-md: 16px
  gutter-lg: 24px
  gutter-xl: 32px
  section: 24px
  page-margin: 16px
```

## Elevation & Depth

MetroPulse uses a **flat, structural border** elevation strategy inspired by physical transit signage. Cards and interactive containers sit on `#FFFFFF` (`surface-container-lowest`) over `#FFFFFF` (`surface`) with crisp `1.5px` borders (`border-outline-variant` or `border-primary`). Avoid heavy drop shadows or frosted-glass blurs.

## Shapes

**Signage Sharp** geometry keeps corners purposeful and disciplined: `8px` (`rounded-DEFAULT` / `rounded-md`) for cards and picker containers, `6px` (`rounded-sm`) for buttons and inputs, and `9999px` (`rounded-full`) reserved strictly for status pills, route stop dots, and commuter pass balance badges.

```yaml
rounded:
  xs: 4px
  sm: 6px
  DEFAULT: 8px
  md: 8px
  lg: 12px
  full: 9999px
```

## Motion & Micro-interaction

Transitions are brisk and mechanical—interactive button presses and stop swaps resolve within `120ms`, while route fare updates fade cleanly in `180ms`. Animate only `transform`, `opacity`, and color.

```yaml
motion:
  state-change:
    duration: 120ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 200ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
```

## Voice & Content Strategy

- **Tone:** Direct, practical, and reassuring—written for commuters on the move. Never use marketing fluff or buzzwords.
- **Capitalisation:** Sentence case for headings, labels, and button actions; uppercase only for short route codes (`M42`, `EXP`) and `KM` units where appropriate.
- **Terminology:** Use *Pickup stop*, *Destination stop*, *Commuter pass*, *Distance*, and *Fare*.
- **Action Labels:** Verb-first outcomes (`Sign in to ride`, `Buy ticket · $2.40`, `Swap stops`).
- **Numbers & Units:** Always format distances to one decimal place (`6.4 km`) and fares with two decimals (`$2.40`) using `tabular-nums`.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Loading** → `@components/loading.html` — `loading-linear`, `loading-linear-2`, `loading-circular`, `loading-circular-2`, `loading-meter`
