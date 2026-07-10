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

## Decision

Use **Riverpod** (`flutter_riverpod`) for state management.
Layer-first folder structure: `core/` → `models/` → `repositories/` → `providers/` → `theme/` → `widgets/` → `screens/`.

## Alternatives considered

| Approach | Why rejected |
|----------|-------------|
| **Bloc** | Valid choice, but requires events, states, and BLoC classes per feature — more boilerplate for a single-screen app. Better suited to larger teams and multi-screen flows with complex event chains. |
| **Provider** | Lighter than Bloc but predates Riverpod; lacks compile-time safety, auto-dispose, and family modifiers. Riverpod is effectively Provider's successor. |
| **setState + InheritedWidget** | What the starter file uses. No testability, no separation of business logic from UI, no lifecycle safety. Explicitly penalised by the assignment rubric. |
| **GetX** | Runtime reflection, global state by default, no type safety — patterns that don't scale and are hard to reason about in a solo-engineer context. |

## Consequences

- Business logic lives in providers, not widgets — testable without widget
  plumbing.
- `AsyncValue<T>` gives us loading/error/data for free for every network call.
- `autoDispose` ensures no stale state leaks across tenant switches.
- Riverpod's test framework (`ProviderContainer`) allows unit-testing providers
  without `WidgetTester`.
- Adds one dependency (`flutter_riverpod`) with a stable API and wide ecosystem
  adoption.
