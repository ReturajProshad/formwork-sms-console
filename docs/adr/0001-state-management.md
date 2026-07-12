# ADR-0001: State Management and Architecture

**Status:** Accepted
**Date:** 2026-07-10

## Context

The SMS Console is a single-screen Flutter app that sends SMS, shows paginated
message history, and displays a monthly cost breakdown. The app talks to a
multi-tenant backend and must handle loading, empty, error, and success states
for every async operation.

The starter file uses raw `setState` with global static state (`AppState`) and
ad-hoc `FutureBuilder` — business logic in widgets, no typed data layer, no
mounted checks, and state that can become inconsistent.

## Decision — State Management

Use **Riverpod** (`flutter_riverpod`).

## Decision — Folder Structure

Layer-first, not feature-first: `core/` → `models/` → `repositories/` → `providers/` → `theme/` → `widgets/` → `screens/`.

## Decision — Responsive Layout

`LayoutBuilder` with a single breakpoint at 600 px: single-column scroll on
mobile, two-column fixed+scroll on desktop. The breakpoint is deliberately
coarse — the app has one screen, so a single switch is simpler to test and
reason about than a multi-breakpoint adaptive shell.

## Alternatives considered — State Management

| Approach | Why rejected |
|----------|-------------|
| **Bloc** | Valid choice, but requires events, states, and BLoC classes per feature — more boilerplate for a single-screen app. Better suited to larger teams and multi-screen flows with complex event chains. |
| **Provider** | Lighter than Bloc but predates Riverpod; lacks compile-time safety, auto-dispose, and family modifiers. Riverpod is effectively Provider's successor. |
| **setState + InheritedWidget** | What the starter file uses. No testability, no separation of business logic from UI, no lifecycle safety. Explicitly penalised by the assignment rubric. |
| **GetX** | Runtime reflection, global state by default, no type safety — patterns that don't scale and are hard to reason about in a solo-engineer context. |

## Alternatives considered — Folder Structure

| Approach | Why rejected |
|----------|-------------|
| **Feature-first** (`send/`, `history/`, `cost/`) | Premature for a single-screen app. Features in this app share types (`Money`, `SmsMessage`) and providers — a feature split would force cross-feature imports or shared modules anyway. Layer-first keeps dependency direction explicit: data never imports UI, UI always imports data. |
| **Flat** (all .dart in `src/`) | No discoverability. 15+ files in one directory is harder to navigate than 8 directories with clear responsibility labels. |

## Alternatives considered — Responsive Layout

| Approach | Why rejected |
|----------|-------------|
| **ResponsiveBreakpoint package** | Adds a dependency for what `LayoutBuilder` does natively. The app has one screen and one breakpoint — a package is overkill. |
| **Single scrollable (phone layout at all sizes)** | Wastes horizontal space on desktop. The form and cost card are small enough to stay visible while the message list scrolls independently. |
| **Multi-breakpoint (phone / tablet / desktop)** | The app has two natural states (narrow enough for one column, wide enough for two). A third breakpoint adds test surface with no user-facing benefit. |

## Consequences

- Business logic lives in providers, not widgets — testable without widget
  plumbing.
- `AsyncValue<T>` gives us loading/error/data for free for every network call.
- `autoDispose` ensures no stale state leaks across tenant switches.
- Riverpod's test framework (`ProviderContainer`) allows unit-testing providers
  without `WidgetTester`.
- Layer-first means a new engineer can find any file by knowing its
  responsibility (model, repository, widget) without guessing which feature
  folder it lives in.
- Single 600 px breakpoint keeps the layout logic in one file
  (`sms_console_screen.dart`) with two simple widgets (`_MobileLayout`,
  `_DesktopLayout`).
- Adds one dependency (`flutter_riverpod`) with a stable API and wide ecosystem
  adoption.
