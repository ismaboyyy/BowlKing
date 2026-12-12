# Architecture

This file details the game's architecture.

## Diagrams

Each has a PDF export next to it.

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
- Each page has its own Cubit, except `NoMotionSensorPage`, which has nothing to do.
- Throw setup, Swing, Result and Throw not detected are views of one `GamePage`, picked by the `GameCubit` state. The back button can't jump back mid-throw.
- The system back is disabled on Game and Game over, so a game is never lost by accident. On Throw setup, a Home chip leaves, and asks first once a ball has been thrown.

### Splash

- The splash waits for its animation, the motion sensor check and the language, all in parallel, so Home shows up in the right language.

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
- Once the aim is locked, the detector reports the peak swing speed so far. It drops back if that swing turns out to go backwards. `GameCubit` turns it into power with the same rule as the throw result.

### Throw animation

- `ThrowAnimation` draws the ball roll, the pin fall and the hero text on Result. It decides nothing: `GameCubit` gives it the pins and the ball.
- The Result view plays the sounds and the pin knock vibration from its callbacks, so they stay in time with the animation.
- `preview/` shows the throw animation, Game over and No motion sensor outside the game: `flutter run -t preview/<name>_preview.dart` from `game/`.

### Touch feedback

- Shared controls request a light tap through `HapticsRepository`; its data source uses a short Android vibration and the native iOS selection tick.

### Motion sensor availability

- The throw needs both the gyroscope and the accelerometer. On the splash and on Swing, an error or no reading in time from either means it is missing.
- The app then shows No motion sensor, which names the missing sensor (gyroscope, accelerometer or both), until the player closes it.

### Throw detection

Current rule, to confirm after more tests on phones.

- Each attempt calibrates on the lane with the phone still in the player's chosen grip; the accelerometer establishes vertical before live aiming.
- A throw is a backswing, then a stronger turn back the other way; its axis comes from the backswing and either hand works.
- The speed is the forward peak in rad/s, measured until a sustained drop or the capture limit; cancel and sensor errors still stop detection immediately.
- Confirming the heading freezes the aim and starts the throw detection window; failed calibration means no accelerometer.
- A clearly backwards swing does not count; a sideways one does. Forward comes from how the phone is held as the heading is confirmed. No other throw before the timeout means "not detected".

Detection timing lives in `domain/entities/throw_detection.dart`, heading in `throw_aim.dart`, and sensor sampling in `device/datasources/motion_data_source.dart`. Cancel stops both sensor subscriptions.

### Fake motion sensors (debug only)

Simulators have no motion sensors. Each flag fakes one sensor; a sensor without its flag is checked for real. With any flag, throws are faked. Release builds ignore them.

| Command (from `game/`) | Effect |
| --- | --- |
| `flutter run --dart-define=FAKE_GYROSCOPE=true --dart-define=FAKE_ACCELEROMETER=true` | Both sensors are found. Every throw is detected after a short wait, at a fixed speed |
| Same, plus `--dart-define=FAKE_THROW_DETECTION=false` | Same, but every throw is not detected |
| `flutter run --dart-define=FAKE_GYROSCOPE=true` | On a simulator, No motion sensor names the accelerometer |
| `flutter run --dart-define=FAKE_ACCELEROMETER=true` | On a simulator, No motion sensor names the gyroscope |
| `flutter run` | On a simulator, No motion sensor names both |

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
| Motion sensors | `sensors_plus` (gyroscope and accelerometer) |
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
    ├── preview/                    # screen previews, run with flutter run -t, not shipped
    └── lib/
        ├── main.dart               # wiring only: data sources, repositories, cubits, app
        ├── app/                    # presentation layer
        │   ├── theme/
        │   ├── l10n/
        │   ├── cubits/             # app-wide cubits above MaterialApp (LocaleCubit, AudioCubit)
        │   ├── widgets/            # shared components
        │   └── pages/<name>/       # page, cubit, state (no_motion_sensor: page only, game: one widget per view)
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
