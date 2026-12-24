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

## Store app

`prod` is the store app (`com.drivesaathi.app`). It has no developer tools and
can only be signed with the upload key, which is never in git.

```bash
bash tool/create_upload_key.sh   # once; you type the password yourself
flutter build appbundle --release --flavor prod -t lib/main_prod.dart
python3 tool/check_store_build.py --upload build/app/outputs/bundle/prodRelease/app-prod-release.aab
```

Without the key the build stops and says why. CI builds an unsigned one with
`ORG_GRADLE_PROJECT_unsignedStoreBuild=true`, which Play refuses.

`store/` holds everything for Google Play. Start with
[store/play-console.md](store/play-console.md).

| File | Makes |
| --- | --- |
| `store/icon/make_icons.py` | app icons and the store icon |
| `store/listing/make_pictures.py` | store screenshots and banners |
| `store/privacy/make_policy.py` | the privacy policy page |

## Google services

The app builds and works without any of them. What is not connected stays
hidden in the store app; the dev app uses stand-ins and Google's test ads.

| Part | Set up with |
| --- | --- |
| Feedback, crash reports, usage counts, fuel prices, Google Drive backup | [store/firebase.md](store/firebase.md) |
| Ads and the consent question | [store/ads.md](store/ads.md) |
| Pro, the one-time purchase | [store/pro.md](store/pro.md) |

Only the four files in `lib/platform` for ads, Drive, Firebase and Pro may go
online; a test keeps it that way.

## Tests

```bash
flutter test --exclude-tags golden   # unit and widget tests, any OS
flutter test --tags golden           # screenshots in en / ur / ar, light and dark
flutter test --tags golden --update-goldens   # after an intended UI change
(cd firebase && npm ci && npm test)            # what the feedback server accepts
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
| `lib/data` | Drift database (offline, sync-ready columns), repositories, and the rules for backup, ads, Pro and usage counts |
| `lib/platform` | Everything that talks to Android or Google |
| `lib/features` | The screens, one folder each |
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

Inter, Noto Nastaliq Urdu and Noto Naskh Arabic, from the
Google Fonts repository under the SIL Open Font License (see
`assets/fonts/OFL-*.txt`).
