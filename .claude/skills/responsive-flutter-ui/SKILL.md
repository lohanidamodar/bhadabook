---
name: responsive-flutter-ui
description: >-
  Use this skill when building or extending screens, tabs, dialogs, or widgets
  in BhadaBook — including adding new multi-platform features such as a Shared
  Water Tanker Splitter tab. Enforces BhadaBook's 3-tier responsive breakpoints,
  package:material_ui import guardrail, Nepali Rupee (Rs.) formatting, Riverpod 3
  without codegen, bilingual en/ne l10n, and WCAG AA accessibility.
---

# BhadaBook Responsive Flutter UI & Ledger Conventions

Follow these exact rules whenever adding a new tab, screen, or widget to BhadaBook.

## 1. Material & Design-System Guardrails

- **Always import `package:material_ui/material_ui.dart`**, NEVER `package:flutter/material.dart`. `test/no_frozen_material_test.dart` enforces this across `lib/`.
- **Tokens only:** Use `Spacing`, `Radii`, `Sizes`, `BorderWidths`, `Motion`, and `Breakpoints` from `lib/core/theme/tokens.dart`.
- **Theme colours only:** Never hardcode `Color(0xFF...)`. Use `Theme.of(context).colorScheme` (`surfaceContainerLow`, `primaryContainer`/`onPrimaryContainer`, `tertiaryContainer`/`onTertiaryContainer`, `errorContainer`/`onErrorContainer`, `outlineVariant`).
- **No `withOpacity`:** Use `.withValues(alpha: ...)`.

## 2. Exact 3-Tier Adaptive Breakpoint Contract

Read breakpoints strictly through `lib/core/util/responsive.dart` — never scatter raw `MediaQuery.of(context).size.width` checks:

| FormFactor | Width | Helper | Navigation Chrome (`AppShell`) | Content Pattern |
| :--- | :--- | :--- | :--- | :--- |
| `compact` | `< 600px` | `context.isCompact` | Bottom `NavigationBar` + modal drawer + FAB | Single-column scrollable list (`Spacing.fabClearance` bottom padding if FAB is shown) + modal bottom sheet for details |
| `medium` | `600px – 1023px` | `context.isMedium` | `NavigationRail` (`labelType: all`) | Two-column layout using paired `Row`/`Expanded` cards (never fixed-height `GridView` tiles that overflow at 200% text scale) |
| `expanded` | `>= 1024px` | `context.isExpanded` | Persistent inline `NavigationDrawer` | Master-detail split pane (`Row` with `VerticalDivider(width: 1)` and separate `FocusTraversalGroup`s) or forms capped with `ContentWidth` |

## 3. Nepali Rupee (`Rs.`), Bikram Sambat & Bilingual `l10n`

- **Currency:** Format every rupee amount with `BillingCalculator.formatRs(amount)` from `lib/features/ledger/services/billing_calculator.dart` (outputs `Rs. 12,450` or `Rs. 12,450.50`).
- **Pure Dart math:** Keep split/billing calculations in a pure Dart service (zero Flutter imports) with unit tests under `test/`.
- **Bikram Sambat dates:** Use `currentBsMonthLabel()` / `formatBsDate()` from `lib/features/ledger/data/seed_data.dart` (`nepali_utils`).
- **Bilingual strings:** Never hardcode user-visible text. Add every key to **both** `lib/l10n/app_en.arb` and `lib/l10n/app_ne.arb`, then run `flutter gen-l10n`.
- **Feedback:** Use `context.toast(...)` and `context.confirm(...)` from `lib/core/ui/feedback.dart`.

## 4. Adding a New Tab (e.g., Shared Water Tanker Splitter)

1. **Feature folder:** Create `lib/features/<feature>/` with `models/`, `services/` (pure Dart math), `providers/` (Riverpod 3 `NotifierProvider`, no codegen), `widgets/`, and `<feature>_screen.dart` (body content only — `AppShell` owns the `Scaffold`).
2. **Reuse rooms from ledger:** Watch `ledgerNotifierProvider.select((s) => s.rooms)` to pull active rooms/tenants automatically into equal or custom-weight expense splits.
3. **Register route & destination:**
   - Add the path constant to `lib/core/router/routes.dart`.
   - Insert a `StatefulShellBranch` **before** Settings in `lib/core/router/router.dart`.
   - Add the matching `ShellDestination` (with Material `Icons.*` + `selectedIcon`) **before** Settings in `AppShell.destinationsOf` (`lib/features/shell/app_shell.dart`).
4. **Update tests:**
   - Add the new screen to `screens` in `test/accessibility_test.dart` and update `destinations` count in `desktop focus order`.
   - Add unit tests for the calculation service and viewport tests at `390x844`, `800x1024`, and `1280x800`.

## 5. Accessibility & Verification Checklist

- Minimum `48×48` touch targets (`Sizes.minTouchTarget`).
- `tooltip` on every `IconButton` / `FloatingActionButton`; `ExcludeSemantics` on decorative icons.
- Use `Wrap` / `Expanded` so every layout survives **200% text scale** with zero RenderFlex overflows.
- Run `flutter analyze` (0 issues) and `flutter test` (100% passing) before finishing.
