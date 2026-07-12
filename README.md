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

## Screenshots

| Platform | 360px (mobile) | 1400px (desktop) |
|---|---|---|
| Web | ![Web at 360px](screenshots/web-360.PNG) | ![Web at 1400px](screenshots/web-1400%20px.PNG) |
| Android | ![Android at 360px](screenshots/mobile-360px.PNG) | — |

## What I deliberately did not do

- **No `HttpSmsRepository`** — the contract is typed and the fake covers every
  error path the real API would return. Building an HTTP client before the
  endpoint contract is stable would be premature.
- **No i18n** — out of scope for 6–8 hours. Strings are inlined in widgets.
- **No pull-to-refresh** — the message list reloads on send and can be
  invalidated manually via the provider.

## Platform notes

Tested on:
- Android (physical device, API 34)
- Web (Chrome, Windows)

The `LayoutBuilder` breakpoint at 600 px switches between mobile (single-column
scroll) and desktop (two-column) layouts. On desktop the message list gets 60%
of the horizontal space; on mobile everything stacks and scrolls natively.

### What actually differed across platforms

- **Scroll behavior differs by layout (deliberate).** At 360 px the entire
  screen (`SingleChildScrollView`) scrolls as one page — the form, cost card,
  and message history all move together. At 1400 px the left panel (form +
  cost) stays fixed while only the message list scrolls independently. This
  is the standard master-detail desktop pattern: the send form is always
  accessible without scrolling back up.

- **Window resize → message list gone (unfixed).** When resizing from 360px to
  1400px, the `LayoutBuilder` swaps the entire widget subtree. The
  `MessageList` is a `ConsumerStatefulWidget` holding `_allMessages` in local
  state. The new instance mounts with an empty list, and `ref.listen` only
  fires on *changes* — the cached `FutureProvider` value doesn't re-emit,
  so `_allMessages` stays empty. A proper fix would move pagination state
  into a `Notifier` so it survives layout swaps; this remains TODO.
- **Scrolling physics** — Android overscrolls with a glow; desktop shows a
  scrollbar. Both work, but the feel differs.
- **Text selection** — desktop Flutter supports `SelectionArea` natively;
  on mobile, long-press select works but is less discoverable.
- **Font rendering** — identical across platforms (Material default).
- **Text input** — works identically on mobile and desktop keyboards.

## Tests

```bash
flutter test
```

58 tests: 27 money (parsing, arithmetic, comparison, display, edge cases),
25 repository (all 4 methods × success + every exception path + pagination +
tenant isolation + reset), 5 send-flow widget tests (validation, success,
rate-limit 429, network error, loading state), 1 golden test.

CI runs `flutter test --exclude-tags=golden` (57 tests) because golden
reference images are platform-specific — the reference is generated on
Windows, CI runs on Ubuntu. The golden test is tagged `@Tags(['golden'])`
and can be run locally with `flutter test --tags=golden`.

## License

MIT
