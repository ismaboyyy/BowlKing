# Architecture

This file details the game's architecture.

## Diagrams

| Diagram | File | Shows |
| --- | --- | --- |
| Architecture | `diagrams/architecture-diagram.puml` | The presentation, domain and data layers (data split into `data` and `device`), each page with its Cubit and state, the direction of dependencies, and `main.dart`, which wires them |
| Class | `diagrams/class-diagram.puml` | The domain layer: entities with their fields and relations, use cases, and abstract repositories with their methods. Fields not decided yet are left empty |
| State | `diagrams/state-diagram.puml` | Every Cubit's states, the transitions between them and the navigation between pages |

## Decisions

### Clean Architecture without the package

- We follow the layers and folders of the [`flutter_clean_architecture`](https://pub.dev/packages/flutter_clean_architecture) template, but not the package. It has its own way to refresh the screen, and we already use Cubits for that.

### Wiring

- `main.dart` is the only file that imports `data/` and `device/`. It builds the repositories and app-wide Cubits and hands them to `App`, so a test can build `App` with fakes.

### Pages and navigation

- Flow: Splash, Home, Game, Game over, then Home or Play again.
- Each page has its own Cubit, except `NoGyroscopePage`, which has nothing to do.
- Throw setup, Swing, Result and Throw not detected are views of one `GamePage`, picked by the `GameCubit` state. The back button can't jump back mid-throw.
- The system back is disabled on Game and Game over, so a game is never lost by accident. On Throw setup, a Home chip leaves, and asks first once a ball has been thrown.

### Splash

- The splash waits for its animation, the gyroscope check and the language, all in parallel, so Home shows up in the right language.

### Audio

- `AudioCubit` plays all sounds and the music. It is app-wide, like `LocaleCubit`. The list of sounds is in `docs/gameplay.md`.
- The jingle plays at launch, then the music loops and never stops.
- Screens call `play(sound)` and never wait. If a sound fails, the game goes on in silence.
- The silent switch is respected on iOS, and the music pauses when the app is in the background.

### Language

- English or French. At first launch: the saved language, else the phone's if it is English or French, else English. `ResolveLocale` holds this rule.

### Game and throw

- The rules are in `docs/gameplay.md`. `GameCubit` is the only place that computes the score.
- `PlayThrow` waits for the throw, vibrates (one buzz if detected, two if not), then picks the pins that fall.
- Cancel on Swing, or leaving the app during Swing, goes back to Throw setup and counts nothing.

### Throw animation

- `ThrowAnimation` draws the ball roll, the pin fall and the hero text on Result. It decides nothing: `GameCubit` gives it the pins and the ball.
- The Result view plays the sounds from its callbacks, so the sounds stay in time with the animation.
- `preview/throw_animation_preview.dart` plays sample throws outside the game: `flutter run -t preview/throw_animation_preview.dart` from `game/`.

### Touch feedback

- The shared components give a light tick on tap with `HapticFeedback.selectionClick()`. It is the only device call outside a repository: it carries no data and can't fail.

### Gyroscope availability

- On the splash and on Swing, an error or no reading in time means no gyroscope. The app then shows No gyroscope until the player closes it.

### Throw detection

Current rule, to confirm after more tests on phones.

- A throw is a backswing, then a stronger turn back the other way, within a short window. The axis comes from the backswing, so any grip and either hand work.
- The speed of the throw is the peak turn rate of the forward swing, in rad/s.
- A backwards or sideways swing still counts. Only no throw motion before the timeout is "not detected".

The values to tune are named constants in `domain/entities/throw_detection.dart`: `backswingThreshold`, `forwardThreshold`, `swingWindow`, `swingTimeout` and `readingWindow`. The time between two readings is `samplingPeriod` in `device/datasources/gyroscope_data_source.dart`.

### Fake gyroscope (debug only)

Simulators have no gyroscope. These flags fake it so every screen can be checked. Release builds ignore them.

| Command (from `game/`) | Effect |
| --- | --- |
| `flutter run --dart-define=FAKE_GYROSCOPE=true` | The gyroscope is always found. Every throw is detected after a short wait, at a fixed speed |
| `flutter run --dart-define=FAKE_GYROSCOPE=true --dart-define=FAKE_THROW_DETECTION=false` | Same, but every throw is not detected |

### Settings

- The bumpers choice is saved on the phone. Pins and frames are not: they start at 10 and 10 at each launch.

### Game over and high score

- The high score is saved only if the new score is strictly greater. If saving fails, Game over still shows.
- On Home, a missing or unreadable high score shows 0.

## Technologies

| Area | Choice |
|---|---|
| Framework | Flutter / Dart, Android and iOS, portrait only |
| Architecture | Clean Architecture, repository pattern. Layer layout from the [`flutter_clean_architecture`](https://pub.dev/packages/flutter_clean_architecture) template, without the package itself (see Decisions) |
| State | `flutter_bloc` + `equatable` (Cubits) |
| Gyroscope | `sensors_plus` |
| Haptics | `vibration` (Android `VIBRATE` permission declared) |
| Audio | `audioplayers` (sound effects and background music) |
| Launch screen | `flutter_native_splash` (OS launch screen, black like the splash) |
| Launcher icon | `flutter_launcher_icons` (dev tool, config in `game/pubspec.yaml`, source `assets/images/logos/game-logo.png`). Run `dart run flutter_launcher_icons` from `game/` after the logo changes |
| Storage | `shared_preferences` |
| Localization | `flutter_localizations` + `intl`, ARB files (en, fr) |
| Drawing | `CustomPainter` + `AnimationController` |
| Analysis | `flutter_lints` |
| Tests | `flutter_test` + `bloc_test` (unit, Cubit, widget) |
| Spelling | `cspell` (dev tool, installed with npm, not a Dart dependency) |
| Checks | `scripts/check.sh` (spelling, final newline, format, analyze, tests), run by hand and by the pre-commit hook in `.githooks/` |

## Code structure

```
MA_AdMoApp/
├── docs/
├── scripts/                        # check.sh: spelling, final newline, format, analyze, tests
└── game/
    ├── assets/                     # fonts (with their licenses), images, sound effects and music
    ├── test/                       # mirrors lib/
    ├── preview/                    # throw animation preview, run with flutter run -t, not shipped
    └── lib/
        ├── main.dart               # wiring only: data sources, repositories, cubits, app
        ├── app/                    # presentation layer
        │   ├── theme/
        │   ├── l10n/
        │   ├── cubits/             # app-wide cubits above MaterialApp (LocaleCubit, AudioCubit)
        │   ├── widgets/            # shared components
        │   └── pages/<name>/       # page, cubit, state (no_gyroscope: page only, game: one widget per view)
        ├── domain/                 # domain layer, pure Dart, no Flutter
        │   ├── entities/           # models and their pure logic (scoring, throw simulation, swing evaluation)
        │   ├── usecases/           # actions that combine repositories
        │   └── repositories/       # abstract repositories
        ├── data/                   # data layer: storage
        │   ├── repositories/
        │   └── datasources/        # the only code that talks to storage
        └── device/                 # data layer: sensors, haptics and audio
            ├── repositories/
            └── datasources/        # the only code that talks to the platform
```
