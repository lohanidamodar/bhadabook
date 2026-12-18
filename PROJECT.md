# BhadaBook — project guide

Offline-first Gharbeti & Tenant Sub-Meter Ledger for Nepal

One guide for humans and agents alike. `AGENTS.md` carries the shared working
rails and points here; `CLAUDE.md` is just `@AGENTS.md`, the import form Claude
Code actually follows.

## 1. Scope

**In scope:** features, fixes and refactors within the structure below, with
tests and localized strings.

**Out of scope unless explicitly asked:**

- Publishing, deploying, signing, or uploading builds
- Touching secrets, keystores, `key.properties`, `.env.android`, or API keys
- Large unrelated refactors, or an architecture rewrite
- New packages that duplicate something the project already does
- Committing or pushing

## 2. Working here

**Before changing anything** — read the files you are about to touch, follow
what is already there, and prefer a small focused edit to a broad rewrite. Ask
only when the task is genuinely ambiguous and guessing would be expensive.

**While changing it** — preserve edits already in the working tree. Keep
mechanical changes (a rename, a `dart fix`) in a separate commit from logic.
Use the project's established way of doing a thing rather than inventing a
second one.

**After changing it** — **run the app on a real device or emulator with
`flutter run` and look at what you changed.** Analyzing and testing is not
finishing; see §8. Then say what changed and which files matter, state what you
could *not* verify as plainly as what you could, and never report a command as
passing unless you ran it and saw it pass.

## 3. Stack

| Concern | Choice |
|---|---|
| Material | `package:material_ui` — **not** `package:flutter/material.dart` |
| State | Riverpod 3, no code generation |
| Routing | `go_router` with a `StatefulShellRoute` |
| Localization | `flutter gen-l10n` from `lib/l10n/*.arb` (en, ne) |
| Icons | Material `Icons.*` |
| Backend | none — fully offline |
| Local storage | `sqflite` with numbered SQL migrations |
| Theme | tokens owned by this project |
| Platforms | Android iOS web desktop |

**Dependencies.** Prefer what is already here. Add with
`flutter pub add <package>` rather than hand-editing constraints. Do not add a
package for a few lines of helper logic.

**No code generation.** No `build_runner`, `freezed`, `json_serializable`, or
generated Riverpod providers. Models are written by hand. This is deliberate —
do not introduce a codegen step without asking.

## 4. The one rule that will bite you

**Never import `package:flutter/material.dart`.** Import
`package:material_ui/material_ui.dart` instead.

Both libraries define `ThemeData`, `TextTheme`, `Icon` and friends. They are
different types with the same names, so mixing them produces errors like *"the
argument type 'ThemeData' can't be assigned to the parameter type
'ThemeData'"*. `test/no_frozen_material_test.dart` fails the build if any file
under `lib/` breaks this rule.

Third-party packages that still use frozen Material (`google_fonts`, `go_router`)
are fine — `MaterialUiCompatibilityBridge`, wired into `MaterialApp.builder` in
`core/app.dart`, bridges them.

Three consequences worth knowing:

- Use `googleFontsTextTheme(base, GoogleFonts.inter)` from
  `core/theme/google_fonts_text_theme.dart`, never `GoogleFonts.interTextTheme()` —
  the latter returns a frozen `TextTheme` that `material_ui`'s `ThemeData`
  rejects.
- Localization delegates come from `GlobalMaterialLocalizations.delegates`
  (exported by `material_ui`), covering Flutter, Material and Cupertino. This
  app neither declares nor imports `flutter_localizations`. That package has
  *not* been decoupled — only the Material and Cupertino localizations moved
  out. `GlobalWidgetsLocalizations` stayed with the widgets layer, so
  `material_ui` depends on it for you.
- go_router picks its page type by looking for a *frozen* `MaterialApp`
  ancestor. Routes declared with plain `builder:` silently lose their
  transitions. This project's routes are fine; keep new ones consistent, and
  reach for an explicit `pageBuilder` returning a `MaterialPage` if a
  transition ever goes missing.

The `material-ui` skill in `.claude/skills/` covers this in full.

## 5. Layout

```
lib/
  main.dart                  entry: bootstrap, then runApp
  core/
    app.dart                 root MaterialApp — theme, locale, bridge
    bootstrap.dart           ordered async init  ← REGISTRY
    config/app_config.dart   compile-time config and --dart-define overrides
    error/                   error capture, the on-device log
    hooks/                   analytics + feedback seams, no-op until wired
    router/
      routes.dart            every path constant  ← REGISTRY
      navigation.dart        context.goTo / pushTo / back
      router.dart            the router itself
    settings/                AppSettings model + persisted controller
    theme/                   tokens, accent palette, ThemeData, font bridge
    ui/                      shared widgets: views, async_view, feedback
    util/                    responsive, launcher, text scale
    storage/                 appDataDirectory(): where app files live
    db/                      database + numbered migrations
  l10n/                      app_en.arb, app_ne.arb, generated output
  features/
    <feature>/               one folder per feature
    settings/
      tiles.dart             settings rows  ← REGISTRY
      diagnostics_screen.dart  the captured error log
```

### The three registries

Extending the app means adding an entry to one of these, not editing shared
code. That is what lets two features be added without touching the same lines.

| Registry | Add to it when |
|---|---|
| `core/bootstrap.dart` | you need async work before the first frame, or a resource handed to a provider |
| `core/router/routes.dart` + `router.dart` | you add a screen |
| `features/settings/tiles.dart` | you add a settings row |

## 6. Conventions

- **No hardcoded values.** Spacing, radii, durations and border widths come
  from `core/theme/tokens.dart`. Colours come from `Theme.of(context).colorScheme`.
- **No hardcoded strings.** Everything user-visible goes through
  `AppLocalizations.of(context)`, with entries in **both** `app_en.arb` and
  `app_ne.arb`.
- **One widget per file** unless a widget is private to its parent and used
  nowhere else.
- **Immutable models** with `copyWith`. Use an explicit `clearX` flag to set a
  nullable field back to null.
- **Provider naming:** `xRepositoryProvider`, `xControllerProvider` (async
  actions), `xProvider.family` (keyed lookup), `xNotifierProvider` (mutable
  state).
- Prefer `ref.watch(p.select((s) => s.field))` over watching a whole object
  when a widget needs one field.
- Handle loading, error and empty states. `core/ui/` has `AsyncView`,
  `EmptyView`, `ErrorView` so you do not rewrite them per screen.

## 7. Responsive layout and accessibility

One codebase adapts by **width**, never by operating system. Platform checks
are for platform capabilities only.

`core/util/responsive.dart` owns this. Do not scatter raw width checks.

| Class | Width | Shape |
|---|---|---|
| `compact` | `< 600` | Bottom `NavigationBar`, single-column floor/room list, floating `+` button for quick meter entry |
| `medium` | `600–1023` | `NavigationRail`, two-column room grid |
| `expanded` | `>= 1024` | Persistent `NavigationDrawer` + master-detail split pane (room matrix on left, live bill breakdown & meter history on right) + `Cmd/Ctrl + K` to add a room |

- `context.isCompact / isMedium / isExpanded / useRail`
- `context.gridColumns()` for card grids
- `ContentWidth` caps text-shaped content — never stretch a form or prose
  edge-to-edge on a desktop window
- The shell owns navigation; a destination renders body content only

**Proof obligation:** any new or meaningfully changed screen is checked at a
phone width *and* a desktop width. When the adaptive behaviour matters, the
widget test covers both.
### The accessibility baseline

Every screen meets these, and `test/accessibility_test.dart` checks each one
the app ships with, in the light and the dark theme, at phone and desktop
sizes:

- **Labels.** Anything tappable has a label a screen reader can announce. An
  `IconButton` gets a `tooltip`; a custom control gets `Semantics(label:)`; a
  decorative icon gets `ExcludeSemantics`. A `Text` whose glyphs say nothing
  on their own (a lone "A") gets a `semanticsLabel`.
- **48dp targets.** `Sizes.minTouchTarget` in `core/theme/tokens.dart`. The
  theme keeps the full hit area on desktop too, where Flutter would otherwise
  shrink it. Something may *look* smaller; its hit area may not.
- **AA contrast in both themes.** Text colours come from the colour scheme,
  never a raw `Color`, and `test/theme_contrast_test.dart` holds every accent
  to 4.5:1 in both themes. A colour you add for text gets a line there.
- **200% text.** The device text size is never capped: at 200% the app
  renders at 200%, times the in-app size (`core/util/text_scale.dart`). Lay
  out for it: scroll instead of fixing a height, and let a row of buttons
  wrap (`OverflowBar`, `Wrap`) instead of overflowing.
- **Desktop focus order.** Tab finishes the navigation before it enters the
  content, because each is its own `FocusTraversalGroup`. Give a region with
  its own internal order (a toolbar, a form beside a list) a group of its own
  too.

A new screen joins the checks by adding an entry to `screens` in
`test/accessibility_test.dart` saying how to reach it. Do that for every
screen you add: the guidelines catch an unlabelled button or a 40dp target the
moment it lands.

## 8. Testing

- Tests live in `test/`, mirroring `lib/`.
- `test/no_frozen_material_test.dart` — guards the rule in §4. Do not delete it.
- `test/database_test.dart` — applies every migration to an in-memory database.
  Malformed SQL is a valid Dart string right up until SQLite rejects it at
  first launch, so this is the only thing standing between a bad migration and
  a device.
- `test/app_smoke_test.dart` — the app builds, routes and renders. Shallow on
  purpose: it exists to fail loudly when startup breaks.
- `test/error_logger_test.dart` — deduplication, the size cap, and surviving a
  corrupt stored log.
 `test/accessibility_test.dart` — the baseline in §7, on every screen.
- `test/theme_contrast_test.dart` — AA contrast for every accent, both themes.
- `test/hooks_test.dart` — the analytics and feedback seams stay no-ops until
  something is installed.
- `test/support/test_app.dart` — `pumpApp` runs the real app with test
  overrides. Use it rather than building a `ProviderScope` by hand, so a new
  provider that needs overriding is added in one place.

`.github/workflows/ci.yml` runs `flutter analyze` and `flutter test` on every
push and pull request. That is what makes the guarantees above binding rather
than aspirational — a guard nobody runs is not a guard. Releasing stays
separate and manual.

Write a test for logic worth trusting: parsing, formatting, state transitions,
anything with a branch. Do not chase coverage on generated or trivial code.

### Analysis is not proof — run it

**Always run the app on a connected device or emulator before calling a change
done.** A green `flutter analyze` and a green `flutter test` say the code is
well-formed, not that it works.

This is not a general principle; it is what this stack does. Every one of these
passes analysis and fails only at runtime:

- A malformed SQL migration is a perfectly valid Dart string until SQLite
  rejects it, and the app then dies on first launch.
- go_router silently drops route transitions under a `material_ui`
  `MaterialApp` — screens snap instead of animating (§4).
- A theme falls back to defaults when a package resolves the frozen Material
  `Theme` instead of this one.
- A plugin that is fine on the host fails on the device: a permission, a
  missing platform channel, an unavailable service.

```sh
flutter devices          # what is actually connected
flutter run              # then exercise the screen you changed
```

Prefer the Dart MCP's `launch_app` plus `get_runtime_errors` over watching a
terminal — reading the app's real errors is the point.
No device to hand? `android emulator list`, then
`android emulator start <avd>`.

**If you genuinely cannot run it** — no device, no emulator, a platform you
cannot build for — say so explicitly and name what is therefore unverified.
Silence reads as "I checked", and that is the one thing it must never mean.

## 9. When something goes wrong at runtime

`core/error/` captures errors the app cannot otherwise tell you about. All
three routes out of a Flutter app are covered: `FlutterError.onError` for build
and layout failures, `PlatformDispatcher.onError` for uncaught async errors,
and a guarded zone around `main` for everything else.

This matters more here than in an ordinary project. The two worst failure modes
in a `material_ui` app — a lost route transition, a theme silently falling back
— pass `flutter analyze` and appear only on a device you do not have.

- Records are deduplicated by a stable fingerprint and capped at 50, so a crash
  loop costs one row rather than filling the device.
- Everything stays on the device. Settings → Diagnostics shows the log, and
  sharing it is the user's deliberate act.
- `ErrorLogger.instance.record(error, stackTrace)` (or
  `ref.read(errorLoggerProvider)`) records something you caught yourself.
- Catching an error and showing a message is still right. Record it as well
  when you would want to know it happened.

## 10. Commands

```sh
flutter pub get
flutter analyze          # zero errors and zero warnings before you call it done
flutter test
flutter run              # on a device; see §8
flutter pub add <pkg>
```

Release builds are run only when explicitly asked:

```sh
flutter build apk --release
flutter build appbundle --release
```

## 11. Common tasks


### Add a screen

1. `lib/features/<name>/<name>_screen.dart` — body content, not a `Scaffold`,
   if it is a shell destination
2. Add its path to `core/router/routes.dart`
3. Register it in `core/router/router.dart`
4. Add its strings to **both** `.arb` files

### Add a string

Add the key to `lib/l10n/app_en.arb` **and** `lib/l10n/app_ne.arb`, then rebuild.
`generate: true` in `pubspec.yaml` regenerates `AppLocalizations` on the next
`flutter run`/`build`; `flutter gen-l10n` does it on demand.

### Add a database migration

1. Write `lib/core/db/migrations/vN_<name>.sql`
2. Append it to `migrations` in `lib/core/db/migrations/migrations.dart`
3. Bump `kSchemaVersion`

Migrations run in order on open, each applied at most once. `flutter test`
proves they apply — run it.
### Connect analytics or in-app feedback

`core/hooks/analytics.dart` and `core/hooks/user_feedback.dart` are interfaces
with no-op defaults: nothing leaves the device, and no feedback row appears in
Settings, until a real implementation is installed.

1. Implement `Analytics` or `UserFeedback` over the package
2. Override `analyticsProvider` or `userFeedbackProvider` in `main.dart`
3. Update the privacy policy and the stores' data-safety answers before
   shipping it: usage data leaving the device is a disclosure, not a detail

Settings shows "Send feedback" by itself once `isAvailable` is true.

## 12. Tooling — use it when it is there

Prefer a real tool over shelling out by hand. Each of these is optional: check
once, use it if present, fall back quietly if not. Never make a task fail
because a tool is missing.

### Dart / Flutter MCP

`.mcp.json` declares it, and it ships **inside the Dart SDK** (`dart
mcp-server`) so there is nothing to install. One server covers both languages:

- `analyze_files`, `run_tests`, `dart_fix`, `dart_format`
- `launch_app`, `hot_reload`, `hot_restart`, `stop_app`, `list_devices`
- `get_runtime_errors`, `get_app_logs`, `widget_inspector`
- `pub`, `pub_dev_search`, `read_package_uris`

Reach for it before `flutter run` in a terminal: it is the difference between
reasoning about this app and actually running it. **This matters more here than
usual** — the two worst `material_ui` failures (§4) pass `flutter analyze` and
appear only at runtime, so reading real runtime errors is how you catch them.

### Android CLI

Google's `android` command, in the SDK's `cmdline-tools/latest/bin`. Newer and
much broader than `adb`; if it is on PATH, prefer it.

| Command | Use |
|---|---|
| `android info` | SDK path, connected devices, config — start here when something is off |
| `android emulator list` / `start <avd>` | boot a device without opening Android Studio |
| `android screen capture` | device screenshot straight to PNG (no `adb shell screencap` + `pull` dance) |
| `android layout` | the running app's layout tree, for debugging what actually rendered |
| `android docs search "..."` | official Android documentation, rather than guessing |
| `android sdk install/list` | fix a missing platform or build-tools package |
| `android install <apk>` | incremental install, faster than `adb install` |

`flutter run` and `flutter build` stay the build path for this project — the
Android CLI complements them for device, emulator, SDK and inspection work.

Add `--no-metrics` if you would rather it not report usage.

### Skills

`.claude/skills/` holds skills scoped to this project; they load on demand when
a task matches. See `docs/agent-tooling.md`. These are committed, so they work
offline and can be edited per project.

A dependency can also ship its own skills, teaching an agent that package's
real APIs instead of guessed ones:

```sh
dart run skills@ get       # install skills from packages this app depends on
dart run skills@ list      # what is installed
```

It installs into `.claude/skills/` alongside the committed ones and tracks what
it manages separately, so it will not touch the skills above. Few packages ship
skills yet, so expect "No skills found" for now — it is worth re-running as the
ecosystem fills in.

## Before you call it done

- [ ] The change is scoped to what was asked
- [ ] `flutter analyze` — zero errors, zero warnings
- [ ] `flutter test` passes; new logic has tests
- [ ] **Ran on a device or emulator and exercised the change** — or said plainly
      that you could not, and what is unverified as a result
- [ ] Changed screens checked at compact *and* expanded widths
- [ ] New screens added to `test/accessibility_test.dart`: labelled, 48dp
      targets, AA contrast in both themes, laid out at 200% text
- [ ] Loading, error and empty states handled
- [ ] New strings in **both** `.arb` files
- [ ] No `package:flutter/material.dart` import
- [ ] No hardcoded colours, sizes or strings
- [ ] No unrelated refactor, no unnecessary dependency
- [ ] No secret, keystore or production config touched
- [ ] What you could not verify is stated plainly

## Anti-patterns

- `import 'package:flutter/material.dart'` — see §4
- `GoogleFonts.xTextTheme()` — see §4
- Raw `Color(0xFF…)` in a widget — use the colour scheme
- Literal strings in the UI — use the ARB files
- `withOpacity` — deprecated; use `withValues(alpha: x)`
- Raw width checks in feature widgets — use `core/util/responsive.dart`
- Editing `lib/l10n/app_localizations*.dart` — it is generated

## 13. BhadaBook Domain Specification

BhadaBook is an offline-first **Gharbeti & Tenant Sub-Meter Ledger** for Nepal. All rent, electricity sub-meter, water, waste, and balance carry-forward rules live under `lib/features/ledger/` and are shared with `lib/features/meter/`.

### Adaptive Breakpoints & Navigation Chrome

All layout decisions go through `lib/core/util/responsive.dart` (`context.isCompact`, `context.isMedium`, `context.isExpanded`) backed by `Breakpoints` in `lib/core/theme/tokens.dart`:

- **Mobile (`< 600px`, `FormFactor.compact`):** Bottom `NavigationBar`, modal `NavigationDrawer`, single-column floor/room list, and a floating `+` action button (`FloatingActionButton`) for quick meter entry.
- **Tablet (`600px – 1023px`, `FormFactor.medium`):** Compact `NavigationRail` (`labelType: all`) and a two-column room grid.
- **Desktop & Web (`>= 1024px`, `FormFactor.expanded`):** Persistent inline `NavigationDrawer` alongside a master-detail split pane (scrollable room matrix on the left, live bill breakdown & meter history on the right) plus a `Cmd/Ctrl + K` keyboard shortcut (`CallbackShortcuts`) to add a new room/tenant.

### Feature Structure (`lib/features/ledger/`)

```text
lib/features/ledger/
  models/
    room.dart                # Room (floor, number, tenant, baseRent, ratePerUnit, waterFee, wasteFee, previousBalanceDue)
    meter_reading.dart       # MeterReading (id, roomId, previousReading, currentReading, recordedAt, bsDateLabel)
    monthly_bill.dart        # MonthlyBill (billingMonthLabel, unitsConsumed, electricityCharge, totalDue, paidAmount, remainingBalance, status)
  services/
    billing_calculator.dart  # Pure Dart billing math & Viber/WhatsApp summary formatter (no Flutter imports)
    ledger_repository.dart   # Persistence contract + sqflite (mobile/desktop) & SharedPreferences (web fallback)
  providers/
    ledger_providers.dart    # Riverpod 3 Notifier providers (no codegen), seeded with 4 Kathmandu demo rooms
  widgets/
    summary_banner.dart      # Monthly expected vs. collected rent & outstanding balance overview
    room_card.dart           # Room status card with Paid / Partial / Unpaid badge & Rs. totals
    room_detail_pane.dart    # Live bill breakdown, payment recorder, meter history & Viber copy action
    add_room_dialog.dart     # Dialog to add a room/tenant (triggered via button or Cmd/Ctrl + K)
  ledger_screen.dart         # Adaptive Rooms & Ledger body (single-column / 2-column grid / master-detail)
```

`lib/features/meter/meter_screen.dart` provides **Quick Meter Entry (Field Mode)** wired to the same Riverpod 3 ledger state: select a room, enter the new sub-meter reading, inspect the live unit delta and total bill immediately, record full or partial payment, and copy the formatted Viber/WhatsApp summary with `context.toast(...)`.

### Domain Math Rules (`billing_calculator.dart`)

`BillingCalculator` is pure Dart (unit-tested in isolation, zero widget imports):

1. **Units consumed:** `unitsConsumed = currentReading - previousReading`. Throw `ArgumentError` (and surface validation in UI) if `currentReading < previousReading` or either reading is negative.
2. **Electricity charge:** `electricityCharge = unitsConsumed * ratePerUnit` (default `Rs. 15/unit`, configurable per room).
3. **Total due:**
   ```text
   totalDue = baseRent + electricityCharge + waterFee + wasteFee + previousBalanceDue
   ```
4. **Partial payments & carry-forward:**
   - Support any `paidAmount >= 0` (reject negative payments).
   - `remainingBalance = (totalDue - paidAmount).clamp(0, double.infinity)` — carried forward into next month's `previousBalanceDue`.
   - `BillPaymentStatus`: `paid` (`remainingBalance == 0` and `totalDue > 0`, or `paidAmount >= totalDue`), `partial` (`paidAmount > 0 && remainingBalance > 0`), `unpaid` (`paidAmount == 0 && totalDue > 0`).
5. **Nepali Rupee (`Rs.`) formatting:** Format monetary amounts consistently as `Rs. 12,450` (whole rupees) or `Rs. 12,450.50` when fractional, using `BillingCalculator.formatRs(num amount)` and Bikram Sambat billing period labels via `nepali_utils`.
6. **Viber / WhatsApp summary:** `BillingCalculator.formatViberBillSummary(Room room, MonthlyBill bill, {ViberSummaryLabels? labels})` generates a clean, copy-pasteable breakdown message supporting both English and Nepali labels sourced from `AppLocalizations` (`lib/l10n/`).

### State & Local Persistence

- **State:** Riverpod 3 (`Notifier` / `NotifierProvider`, no codegen). Pre-seeded with 4 realistic Kathmandu sample rooms (`Ground Floor 101`, `First Floor 201`, `First Floor 202`, `Top Floor 301`) with realistic rent, previous meter readings, water/waste fees, and mixed Paid / Partial / Unpaid statuses.
- **Storage:**
  - **Mobile & Desktop:** `sqflite` database opened via `appDataDirectory()` with numbered SQL migrations in `lib/core/db/migrations/` (plus `sqflite_common_ffi` on Windows/macOS/Linux).
  - **Web (Chrome) fallback:** Because `sqflite` does not run on Web, `bootstrap.dart` skips opening SQLite when `kIsWeb` is true and `LedgerRepository` transparently persists serialized JSON into `SharedPreferences` (`localStorage`).
  - **Demo reset:** Provide a confirmed **"Reset Demo Data"** action (in Settings and/or app bar) that restores the 4 default Kathmandu rooms cleanly.
