# Contributing to Double Decision

Thanks for your interest! This is a community, open-source project and
contributions of all kinds are welcome — code, artwork, docs, accessibility,
localization, and ideas.

## Ground rules

- **Keep the science honest.** This app is not a medical device and must never
  claim to diagnose, treat, or prevent disease. Don't add outcome promises.
  Keep the caveats in the README and the About screen intact and accurate.
- **Stay independent.** Don't add trademarks, branding, or copyrighted assets
  from Posit Science / BrainHQ or anyone else. Vehicle and sign art is drawn
  programmatically as generic shapes.
- **No tracking, no accounts, offline-first.** All data stays on the device.

## Development setup

Requires the [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.44+
(Dart 3.12+).

```bash
flutter pub get
flutter run          # or: flutter run -d chrome
flutter analyze
flutter test
dart format .
```

## Before you open a PR

Please make sure the following pass locally — CI runs the same checks:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

## Where the logic lives

The pure game logic (`lib/models/`, `lib/game/`) has no Flutter UI dependencies
and uses injectable randomness and clock, so it's easy to unit-test. If you
change game mechanics, please add or update tests in `test/`.

## Good first issues

- Higher-fidelity vehicle silhouettes and sign artwork.
- Audio / haptic feedback cues.
- Localization (i18n) of UI strings.
- Accessibility passes (screen readers, colour-blind-safe feedback, motion
  reduction).
- Calibration to physical screen size and viewing distance (real degrees of
  visual angle for eccentricity).
- Optional local reminder notifications for sessions and booster blocks.

## Commit & PR style

- Small, focused commits with clear messages.
- Describe *what* changed and *why* in the PR body.
- Link any related issue.

By contributing you agree that your contributions are licensed under the
project's [Apache 2.0 licence](LICENSE).
