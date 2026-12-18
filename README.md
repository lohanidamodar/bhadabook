# BhadaBook — Flutter & Google Antigravity Workshop

60-minute hands-on workshop repository for **"Building Multi-Platform Apps at Warp Speed with Flutter & Google Antigravity."**

We build **BhadaBook** — an offline-first, multi-platform **Gharbeti & Tenant Sub-Meter Ledger** for Nepal, scaffolded with [`beej`](https://github.com/lohanidamodar/beej). Track monthly room rent, electricity sub-meter units (`Rs. 15/unit` default, configurable per room), water & waste fees, partial payments with automatic balance carry-forward, Bikram Sambat dates, bilingual English/Nepali UI, and one-tap **Viber / WhatsApp** rent breakdown summaries.

## Prerequisites

- **Flutter 3.50+** (`stable` channel) — verify with `flutter --version`
- **Google Chrome** (for fast multi-viewport Web testing) or a Desktop / Mobile target
- **`beej` CLI** — `dart pub global activate beej` (or local activation)
- **Google Antigravity** with the official Flutter plugin:
  ```bash
  agy plugin install flutter@antigravity-plugins-official
  ```

## Checkpoint Branches

Switch to any checkpoint branch at any point during the workshop:

| Branch | Checkpoint | What's Included |
| :--- | :--- | :--- |
| `step-0-empty` | `beej` Starter Project | Clean `beej create bhadabook` scaffold (`material_ui`, Riverpod 3, `go_router`, `sqflite`, `en`/`ne` l10n, Bikram Sambat dates, agent config) |
| `step-1-plan` | Domain Spec | Extended `PROJECT.md` defining BhadaBook's adaptive breakpoints, `lib/features/ledger/` architecture, `BillingCalculator` math rules, and Riverpod + `sqflite`/web storage plan |
| `step-2-adaptive-ui` | Multi-Platform UI & Core Logic | Models, `BillingCalculator`, Riverpod 3 providers with 4 seeded Kathmandu rooms, adaptive Mobile/Tablet/Desktop UI, Quick Meter Entry, Viber/WhatsApp summary copy, bilingual `en`/`ne`, and `Cmd/Ctrl + K` shortcut |
| `step-3-complete` | Persistence, Tests, A11y & Skill | `sqflite` + web local-storage persistence, Reset Demo Data, unit & viewport widget tests, accessibility audit fixes, and custom project skill for Module 5 |

### Switching Branches

```bash
git checkout step-1-plan
# or: step-2-adaptive-ui / step-3-complete

flutter pub get
```

## Quick Start

```bash
flutter pub get
flutter run -d chrome
```

On Windows, run `flutter` from PowerShell rather than WSL.

Verify code quality at any checkpoint:

```bash
flutter analyze
flutter test
```

See [PROJECT.md](PROJECT.md) for the full project guide and guardrails.
