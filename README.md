# DriveSaathi

Vehicle costs, mileage and reminders for drivers in Pakistan, the Gulf and the
diaspora. Android first, built with Flutter. Works offline; English, Urdu and
Arabic with full right-to-left layouts.

## Run it

```bash
flutter pub get
dart run build_runner build
flutter run --flavor dev -t lib/main_dev.dart
```

`dev` installs beside the store app (`com.drivesaathi.app.dev`) and adds a
**Component gallery** under Settings with dark-mode and RTL switches. That
gallery is the design reference: there is no separate design file.

Release build for test phones:

```bash
flutter build apk --release --flavor dev -t lib/main_dev.dart
```

## Tests

```bash
flutter test --exclude-tags golden   # unit and widget tests, any OS
flutter test --tags golden           # screenshots of 3 screens in en / ur / ar
flutter test --tags golden --update-goldens   # after an intended UI change
```

Goldens are compared on macOS in CI because font rendering differs by OS.

## Layout

| Folder | What lives there |
| --- | --- |
| `lib/app` | Start-up, providers, router, flavours |
| `lib/core/theme` | Design tokens: colours, type, spacing, radii, motion |
| `lib/core/widgets` | Design-system components (cards, glass, keypad, chart…) |
| `lib/core/format` | Money, distance and digit formatting |
| `lib/domain` | Plain Dart: enums, units, countries, currencies, reminder presets |
| `lib/data` | Drift database (offline, sync-ready columns) and repositories |
| `lib/features` | Screens: onboarding, dashboard, add fuel, settings, gallery |
| `lib/l10n` | `app_en.arb`, `app_ur.arb`, `app_ar.arb` |
| `android/.../MainActivity.kt` | SIM country, time zone, RAM and battery-saver channel |

## Conventions

- Store numbers as integers: distances in metres, money in minor units,
  fuel quantity in thousandths (mL, g, Wh), unit price in thousandths.
- Every user-facing string goes in all three ARB files.
- Use start/end (`EdgeInsetsDirectional`, `AlignmentDirectional`), never
  left/right, so RTL works without extra code.
- Glass is for floating chrome only. Numbers and paragraphs sit on solid cards.
- Schema changes: bump `schemaVersion`, then run
  `dart run drift_dev make-migrations` and commit the new schema and tests.

## Fonts

Inter, Noto Nastaliq Urdu, Noto Naskh Arabic and IBM Plex Sans Arabic, from the
Google Fonts repository under the SIL Open Font License (see
`assets/fonts/OFL-*.txt`).
