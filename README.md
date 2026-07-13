# Double Decision

**A free, open-source, cross-platform reimplementation of the "Double Decision"
speed-of-processing (Useful Field of View) cognitive-training task** — the
exercise used in the ACTIVE trial, whose 20-year follow-up (reported 2026)
linked speed training *plus booster sessions* to roughly a **25% lower risk of a
dementia diagnosis**.

Built with Flutter. Runs on **Android, iOS, web, macOS, Windows, and Linux**
from a single codebase.

> [!IMPORTANT]
> This app is **not a medical device** and does not diagnose, treat, or prevent
> any disease. It is an independent, educational reimplementation of a research
> task — **not affiliated with, endorsed by, or connected to Posit Science,
> BrainHQ, or the ACTIVE study investigators.** Using *this app* has not itself
> been tested in a trial. See [The science](#the-science) and
> [Caveats](#caveats-please-read) below.

---

## What the task is

A scene flashes on screen for a fraction of a second, then is masked. In that
glimpse two things happen at once — the "double decision":

1. **Central task** — a vehicle appears in the middle. *Which one was it?*
2. **Peripheral task** — a Route&nbsp;66 road sign appears out to one side.
   *Where did it appear?*

You answer both. The task is **adaptive**: get both right and the flash gets
shorter (harder); miss and it lengthens (easier). Your score is your
**threshold** — the shortest exposure, in milliseconds, at which you can still
read the scene reliably. **Lower is better.**

As you advance through levels the task gets harder along the same dimensions the
original exercise uses:

| Dimension            | Easy → Hard                                             |
| -------------------- | ------------------------------------------------------ |
| **Exposure time**    | adapts every trial via a staircase (the core score)    |
| **Distractors**      | the sign is alone → up to 7 decoy signs crowd the edge |
| **Eccentricity**     | sign near the centre → pushed out toward the edge      |
| **Vehicle similarity** | very different vehicles → nearly identical silhouettes |
| **Background**       | plain → cluttered                                       |

## The science

The task is modelled on the **speed-of-processing / Useful Field of View (UFOV)**
training arm of the **ACTIVE trial** (Advanced Cognitive Training for
Independent and Vital Elderly) — a randomized controlled trial of **2,832 adults
aged 65+**. Participants trained in one of memory, reasoning, or speed of
processing (or a no-contact control), doing **10 core sessions over ~5–6 weeks**,
with about half of each group also offered **booster sessions**.

A **20-year follow-up** using Medicare claims, published in 2026, found that the
group who did **speed training *with* boosters** had about a **25% lower risk**
of a dementia (including Alzheimer's) diagnosis than controls. Notably:

- Speed training **without** boosters did **not** show a significant effect.
- The memory and reasoning arms did **not** show a significant effect.

The boosters being the differentiator is why this app makes the **protocol** a
first-class feature: it tracks your 10 core sessions and reminds you when the
year-1 and year-3 **booster blocks** come due.

**Primary reference:** ACTIVE 20-year follow-up, *Alzheimer's & Dementia:
Translational Research and Clinical Interventions*, DOI
[10.1002/trc2.70197](https://doi.org/10.1002/trc2.70197).

Researchers quoted in the coverage urged caution: many outcomes were measured
over 20 years, and brain-training benefits have been overstated in the past.
Treat the effect as **plausible and encouraging, not a guarantee**.

## Caveats (please read)

- **Not a medical device.** No diagnosis, treatment, or prevention claims.
- **Independent reimplementation.** Not affiliated with Posit Science / BrainHQ
  (who make the commercial *Double Decision* exercise) or the ACTIVE
  investigators. The name is used descriptively.
- **This app hasn't been trialed.** It reproduces the *mechanics* of the studied
  task; it can't promise the studied *outcomes*.
- **Talk to a professional** about any real concerns regarding memory or
  cognition.

## Features

- Faithful adaptive **double-decision** trials (central 2-alternative vehicle
  choice + peripheral sign localization) with fixation and post-stimulus mask.
- **3-down / 1-up adaptive staircase** on exposure time, with a reversal-based
  threshold estimate (~79% correct).
- **20 levels** scaling distractors, eccentricity, vehicle similarity, and
  background clutter.
- **Protocol tracker**: 10 core sessions + year-1 and year-3 booster blocks,
  with reminders.
- **Progress**: threshold-over-time chart, best score, day streak, session
  history — persisted locally on every platform.
- Accessible, high-contrast UI with large touch targets; light & dark themes.
- **No accounts, no network, no tracking.** All data stays on the device.

## Getting started

Requires the [Flutter SDK](https://docs.flutter.dev/get-started/install)
(3.44+, Dart 3.12+).

```bash
git clone https://github.com/michaelbushe/DoubleDecision.git
cd DoubleDecision
flutter pub get

flutter run                 # runs on a connected device / simulator
flutter run -d chrome       # runs in the browser
flutter test                # runs the unit & widget tests
```

Build for a specific platform:

```bash
flutter build apk           # Android
flutter build ios           # iOS (on macOS)
flutter build web           # Web
flutter build macos         # macOS
flutter build windows       # Windows
flutter build linux         # Linux
```

## Architecture

```
lib/
  main.dart                 app entry: load storage, run app
  app.dart                  MaterialApp, theming, routing
  theme.dart                colour scheme & component styling
  models/
    vehicle.dart            vehicle silhouettes + colour
    level.dart              how the 5 difficulty dimensions scale by level
    trial.dart              a fully-specified trial + its result
    session.dart            a completed session (serialisable)
    program.dart            the ACTIVE-style protocol state machine
  game/
    staircase.dart          adaptive exposure-time staircase
    trial_generator.dart    builds trials from a level (seedable RNG)
    game_controller.dart    per-session state machine (fixation→flash→mask→respond)
  rendering/
    vehicle_shapes.dart     CustomPainter silhouettes (car…truck)
    sign_painter.dart       Route 66 shield + distractor signs
    scene_painter.dart      composes the flashed scene + mask + clutter
  storage/
    stats_repository.dart   shared_preferences persistence (all platforms)
  widgets/                  radial selector, stat tile, threshold chart
  screens/                  home, game, results, progress, program, about
test/                       staircase, level, trial-generator, program, widget
```

The game logic (`models/`, `game/`) is pure Dart with no Flutter UI
dependencies and injectable randomness/clock, so it is fully unit-tested and
deterministic.

## Releasing to the app stores

The project is configured for submission to **Google Play, the Apple App Store
(iOS + macOS), the Microsoft Store, and the Snap Store**, plus a hosted PWA:
per-platform icons and splash screens, app identifiers, iOS/macOS privacy
manifests, an Android release-signing scaffold, MSIX and Snap packaging, store
listing copy, privacy policy, data-safety answers, fastlane metadata, and a
tag-triggered release workflow.

See **[RELEASING.md](RELEASING.md)** for the full per-store walkthrough, and the
[`store/`](store/) folder for listing copy, the privacy policy, and the
data-safety answers. The remaining steps need your own developer accounts and
signing credentials, which are never committed.

## Contributing

Contributions are very welcome — see [CONTRIBUTING.md](CONTRIBUTING.md). Good
first areas: nicer vehicle/sign artwork, audio cues, localization,
accessibility, calibration to physical screen size/viewing distance, and
optional reminder notifications.

## Licence

[Apache License 2.0](LICENSE).

Route 66 and other road-sign motifs are drawn programmatically as generic
shapes for the training task and imply no endorsement.
