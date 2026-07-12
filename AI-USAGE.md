# AI Usage

I used two AI tools in different roles:

- **Claude Code** — architectural decisions, planning, and writing the phase
  guidelines (all in `plan/`, gitignored). Also used as a final review pass
  to catch anything I missed before each commit.
- **DeepSeek V4 Flash** — boilerplate generation, code
  scaffolding, and first drafts once the architecture was decided. Saves
  tokens for the heavy lifting while I keep control of the design.

Every line of AI-generated code was verified by me. I guided the AI on
structure, what to check before writing code, and took its suggestions —
but never let it commit without my review. I did not use AI to avoid
understanding the code; I used it to move faster through the parts I
already knew how to verify. Everything below is stuff I can walk through
line by line.

## What was AI-generated

- **Initial review pass.** I asked Claude Code to diff `sms_console.dart`
  against `API-CONTRACT.md` and list mismatches. It found most of the same
  issues I list in `REVIEW.md`, but the first draft was label-heavy ("poor
  error handling", "bad state management") rather than mechanism-level. I
  rewrote every finding myself so each one names the actual line and the
  actual consequence — e.g. "`loading` is set `true` before the `await` and
  only set `false` after it, so an unhandled exception in `loadCosts()`
  leaves the spinner running forever" instead of "missing error handling".
  The severity ratings and the "≥2 incident-grade" selection were my call,
  not the model's.
- **Boilerplate scaffolding.** Riverpod provider wiring in
  `sms_providers.dart`, the `fromJson`/`toJson` factories in
  `models/*.dart`, and the initial widget skeletons for `SendForm`,
  `CostBreakdownCard`, and `MessageList` started as AI-generated drafts. This
  is the kind of code where I can verify correctness at a glance (does the
  JSON key match the contract? does the type match?), so I let it move fast
  here and just checked the output against `API-CONTRACT.md` field by field.
- **First draft of `Money`.** The scaled-integer approach was my decision
  going in (see below), but the actual `fromDecimalString` parsing logic —
  splitting on `.`, padding the fractional part, handling the sign — was
  AI-drafted and then I stress-tested it by hand against the edge cases in
  `money_test.dart` (negative values, `0.0000`, too-many-decimal-places).
- **Bulk of the test scaffolding.** The AI wrote the initial `group`/`test`
  structure for `money_test.dart` and `sms_repository_fake_test.dart`. I
  added the cases that actually matter for this assignment — the exact
  `0.0079 × 3` assertion, the tenant-isolation test, the cursor-pagination
  test — because those are the tests that would actually fail if I
  reintroduced a Phase-1 bug, and a generic AI-written test suite doesn't
  know which bugs the reviewer is looking for.

## Where the AI was wrong

- **It wanted to add a `Decimal` package dependency for money.** My first
  prompt was something like "handle currency precisely" and it reached for
  `decimal: ^x.x.x` from pub.dev. That's a reasonable answer in the abstract,
  but it's an extra dependency for a problem that a scaled `int` solves with
  zero dependencies and is easier to defend in an interview ("here's exactly
  how the scale factor works") than "here's a library that handles it for
  me." I threw that draft out and wrote `Money` as scaled-int myself.
- **It left a `print()` debug statement in an early draft of
  `FakeSmsRepository.sendSms`** — logging the phone number and body while
  it was "just testing that the flow worked." That's the exact bug I flag as
  Finding #6 in `REVIEW.md` against the _starter_ file, and I caught the AI
  reproducing the same mistake in code it wrote for me. I removed it before
  it ever got committed, which is honestly the moment that made me trust the
  review findings more, not less — the pattern is common enough that even a
  fresh draft reintroduces it if you're not watching for it.
- **It suggested `.env` file loading via a plugin, committed alongside a
  `.env.example`.** Workable, but it initially generated the `.env` file
  itself (with a placeholder key) sitting in the working tree without
  checking whether `.gitignore` covered it. I switched to
  `String.fromEnvironment` / `--dart-define` instead specifically because it
  can't accidentally end up in a commit the way a forgotten `.env` file can.
- **First draft of `MessageList` trusted `messagesProvider` as the single
  source of truth for pagination**, the same way `plan/findings_to_fixes.md`
  describes it (not committed — ask me in the interview). What I didn't fully catch until re-reading it for this
  writeup: `ref.listen(messagesProvider, ...)` clears and replaces
  `_allMessages` on _every_ emission — including the `ref.invalidate(
messagesProvider)` call in `SendForm` after a successful send. If a user
  has scrolled past the first 50 messages and then sends a new SMS, that
  listener wipes the extra pages back down to the first 50. I'm noting it
  here instead of quietly patching it right before the deadline, because I'd
  rather the reviewer hear it from me than find it themselves — it's the
  same root cause as the resize-state-loss bug I already documented in the
  README (pagination state living in local widget state instead of a
  `Notifier`), just a second symptom I hadn't traced through until now.
- **The golden test fails in CI.** The AI wrote a golden test with
  `matchesGoldenFile` but didn't account for platform-specific rendering.
  The reference image was generated on Windows (my dev machine); CI runs on
  Ubuntu Linux where font rasterization differs, so the pixel comparison
  fails. I fixed it by tagging the test `@Tags(['golden'])` and running
  `flutter test --exclude-tags=golden` in CI. The golden test still works
  locally for visual regression checks.
- **The `bulkSend` test is flaky in CI.** The fake repository uses
  `Random()` (seedless) to fail 30% of bulk messages randomly. On CI the
  seed happened to produce 0 failures, so the assertion
  `greaterThan(0)` for FAILED items failed. I fixed it by making `_random`
  injectable via the constructor and passing `Random(42)` in tests —
  deterministic, reproducible, no flakiness.

## What I wrote myself

- **Every judgment call in `REVIEW.md`** — which findings made the cut,
  severities, and the "why it's a bug" reasoning in `plan/why_this_is_bug.md` (not committed — ask me in the interview).
  The AI can list discrepancies against a spec; deciding which one is a
  Critical billing bug versus a Low style nit is not something I outsourced.
- **The architecture decisions**: Riverpod over Bloc/Provider/GetX (and the
  specific reasons in the ADR), `Provider.family.autoDispose` for tenant
  isolation, and the decision to build a fake in-memory repository instead
  of a real `HttpSmsRepository` given the 6–8 hour box. That last one is a
  scoping call I'd defend as the correct trade — the contract is fully
  typed and the fake repo exercises every error path the real API would
  return, so an HTTP client would have been visible effort with no
  corresponding increase in what's actually being tested.
- **The `Money` scale-factor decision** (10⁴, matching the contract's
  four-decimal-place rates) and the negative-value handling in
  `fromDecimalString`, which I rewrote by hand after finding the AI's first
  attempt mishandled the sign when the integer part was `0` (e.g. `-0.5`; see
  commit `604f719` which fixes the original `int.parse(intPart) * _scaleFactor`
  approach).
- **The conscious decision not to implement the
  `ACCEPTED → SENT → DELIVERED` status transition** the contract describes.
  I ran out of runway to build even a simulated polling mechanism cleanly
  within the time-box, and I'm calling that out explicitly here rather than
  leaving it as a silent gap — I'd rather it read as a scoped cut than an
  oversight.
- **Every `mounted` check after `await` in `SendForm`** — the actual send
  logic calls the repo directly from the widget (it's a straightforward
  fire-and-reload), with `mounted` guards at lines 67 and 83. This is a
  per-call-site patch, not an architectural prevention. If I'd moved the send
  into a `Notifier`, the `mounted` class of bug would be structurally
  impossible, but the added abstraction wasn't worth it for one method that
  maps cleanly to a single async call.

If asked to defend any single line of this submission, I can — the parts I
didn't write myself (scaffolding, boilerplate, first drafts) I read closely
enough to know why they're correct or to rewrite them when they weren't.
