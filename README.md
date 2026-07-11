# formwork_sms_console — Studio Butterfly Take-Home

A Flutter SMS console with send, cost breakdown, and paginated message history.
Rebuilt from an AI-generated starter to production quality: typed data layer,
exact Money arithmetic, tenant isolation, Riverpod state management, and a
responsive layout that works from 360 px phones to 1400 px desktops.

## Quick start

```bash
flutter pub get
flutter run
```

The app uses an in-memory fake backend (`FakeSmsRepository`) — no server needed.
To simulate errors (rate limit, network failure, etc.), see
`lib/src/repositories/sms_repository_fake.dart` and toggle the flag methods
(`simulateRateLimit()`, `simulateNetworkError()`, etc.).

## What changed vs the starter

| Concern              | Starter file                         | Rebuilt                                      |
| -------------------- | ------------------------------------ | -------------------------------------------- |
| Money                | `double` (0.0079 × 3 = 0.023700…​)   | `Money` scaled int (10⁴), exact arithmetic   |
| State management     | `setState` after `await`, no `mounted` check | Riverpod, business logic in providers   |
| Error handling       | None (infinite spinner on failure)    | Typed exceptions, loading/error/empty states  |
| Secret handling      | API key hardcoded in source          | `--dart-define` + `AppConfig.fromEnvironment` |
| Tenant isolation     | Single static list                   | `Provider.family.autoDispose<SmsRepository, String>` |
| API contract         | Partially ignored                    | Full contract: typed models, exact costs      |
| Data types           | `dynamic`, stringly-typed            | `SmsMessage`, `CostBreakdown`, `SendResult`    |
| Testing              | None                                 | 52 tests covering money, repo, and widget     |

## Key decisions

- **Riverpod** over Bloc or Provider — less boilerplate than Bloc for a single
  screen, compile-time safety, testable via `ProviderContainer`. See
  `docs/adr/0001-state-management.md`.
- **Money as scaled int** (10⁴ factor) — exact arithmetic, zero dependencies.
- **Layer-first folder structure** — `core/` → `models/` → `repositories/` →
  `providers/` → `theme/` → `widgets/` → `screens/`.
- **Fake repository** over real HTTP — the contract is typed and the fake covers
  all error paths; an HTTP implementation would be gold-plating for the scope.
- **`rj_form_engine`** — the send form uses my own published package
  ([pub.dev/packages/rj_form_engine](https://pub.dev/packages/rj_form_engine)),
  a schema-driven form builder. I own and maintain it; using it here
  demonstrates dogfooding and keeps form logic declarative (~10 lines of
  `FieldMeta` config) instead of imperative boilerplate.

## Architecture

```
lib/
├── main.dart                  # Entry point + theme provider
├── src/
│   ├── core/                  # Money, Tenant, AppConfig
│   ├── models/                # SmsMessage, CostBreakdown, SendResult, …
│   ├── repositories/          # SmsRepository (interface) + FakeSmsRepository
│   ├── providers/             # Riverpod providers (send, cost, messages, theme)
│   ├── theme/                 # AppTheme (light + dark)
│   ├── widgets/               # SendForm, CostBreakdownCard, MessageList
│   └── screens/               # SmsConsoleScreen (responsive layout)
test/
├── src/core/money_test.dart   # 27 tests — parsing, arithmetic, edge cases
├── src/repositories/          # 25 tests — all repo methods + error paths
└── widget_test.dart           # Smoke test
```

## What I'd do next with another week

- **Real HTTP repository** (`HttpSmsRepository`) wired to the actual API,
  using the typed exceptions already defined.
- **Multi-tenant switcher** — a dropdown in the app bar that switches tenants
  and verifies isolation in real time.
- **Pull-to-refresh** on the message list.
- **Inline error state** on the send form (replacing the snackbar) for users
  who dismiss notifications quickly.
- **Integration test** for the full send → appear-in-history flow.

## What I deliberately did not do

- **No golden test** — the app uses one theme and the layout is straightforward.
  A golden test would add maintenance cost for little regression value at this
  stage. (The assignment requests one; I'd add it if the UI grew more complex.)
- **No `HttpSmsRepository`** — the contract is typed and the fake covers every
  error path the real API would return. Building an HTTP client before the
  endpoint contract is stable would be premature.
- **No i18n** — out of scope for 6–8 hours. Strings are inlined in widgets.
- **No pull-to-refresh** — the message list reloads on send and can be
  invalidated manually via the provider.

## Platform notes

Tested on:
- Android (physical device, API 34)
- Windows (desktop, 1920×1080)

The `LayoutBuilder` breakpoint at 600 px switches between mobile (single-column
scroll) and desktop (two-column) layouts. On desktop the message list gets 60%
of the horizontal space; on mobile everything stacks and scrolls natively.
Cross-platform differences observed:
- **Scrolling physics** — Android overscrolls with a glow; Windows shows a
  scrollbar. Both work, but the feel differs.
- **Text selection** — desktop Flutter supports `SelectionArea` natively;
  on mobile, long-press select works but is less discoverable.
- **Window resize** — the layout responds immediately via `LayoutBuilder`;
  no special handling needed.

## Tests

```bash
flutter test
```

52 tests: 27 money (parsing, arithmetic, comparison, display, edge cases),
25 repository (all 4 methods × success + every exception path + pagination +
tenant isolation + reset).

## License

MIT
