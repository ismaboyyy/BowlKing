# BowlKing - User manual

Mobile bowling game in Flutter, made for the MA_AdMoApp course. The game needs an Android or iOS phone with a gyroscope and an accelerometer. [Run the app](#run-the-app) explains how to install it and [Play](#play) how to use it. The [project report](docs/docs/report/report.pdf) has more on the game, including the rules in detail.

## Contents

| Folder | What it contains |
|---|---|
| [`game/lib/app/`](game/lib/app/) | App shell, screens, Cubits, shared widgets, theme and translations |
| [`game/lib/domain/`](game/lib/domain/) | Game rules, entities, use cases and repository interfaces |
| [`game/lib/data/`](game/lib/data/) | Storage data sources and repository implementations |
| [`game/lib/device/`](game/lib/device/) | Motion sensors, audio, haptics and device locale integrations |
| [`game/test/`](game/test/) | Unit, Cubit and widget tests, organized like `game/lib/` |
| [`game/preview/`](game/preview/) | Standalone previews for game screens and animations |
| [`game/assets/`](game/assets/) | Fonts, images, music and sound effects |
| [`docs/specs/`](docs/specs/) | Product specifications and reference screenshots |
| [`docs/design/`](docs/design/) | Design tokens, animation timings and screen references |
| [`docs/diagrams/`](docs/diagrams/) | Architecture, class and state diagrams with PDF exports |
| [`docs/docs/report/`](docs/docs/report/) | Project report ([PDF](docs/docs/report/report.pdf)) and its annexes |
| [`scripts/`](scripts/) | Project check script |
| [`.github/`](.github/) | Pull request template and GitHub workflows |

[Read the project report (PDF)](docs/docs/report/report.pdf).

## Getting started

Run once, after cloning:

```bash
git config core.hooksPath .githooks
npm i -g cspell @cspell/dict-fr-fr
cd game && flutter pub get
```

Then read [CONTRIBUTING.md](CONTRIBUTING.md) before your first commit.

## Run the app

Run these commands from `game/`. List the available devices and copy the id of the one you want:

```bash
flutter devices
```

### iPhone simulator (on Mac)

The simulator has no gyroscope or accelerometer, so run it with the fake sensor flags (see [docs/architecture.md](docs/architecture.md)). The device name comes from `flutter devices`, for example `iPhone 17`.

```bash
open -a Simulator
flutter run -d "iPhone 17" --dart-define=FAKE_GYROSCOPE=true --dart-define=FAKE_ACCELEROMETER=true
```

To make every throw "not detected" instead:

```bash
flutter run -d "iPhone 17" --dart-define=FAKE_GYROSCOPE=true --dart-define=FAKE_ACCELEROMETER=true --dart-define=FAKE_THROW_DETECTION=false
```

Leave out one flag to see No motion sensor name that sensor, or both to see it name both.

The flags are ignored in release builds. A real iPhone never needs them.

### Real iPhone

1. Plug in the phone with a cable, unlock it and tap Trust.
2. Turn on Developer Mode in Settings > Privacy & Security, then restart the phone.
3. Run the app:

   ```bash
   flutter run -d <device-id>
   ```

4. On the first launch, trust your developer profile in Settings > General > VPN & Device Management, then run the command again.

A debug run (the default) supports hot reload. While `flutter run` is running, press `r` in the terminal to hot reload, `R` to hot restart and `q` to quit. The same keys work on the simulator.

A debug build only works while it is attached to `flutter run`. To keep an app on the phone that opens on its own, install a release build, with no hot reload:

```bash
flutter run -d <device-id> --release
```

If signing fails, open `game/ios/Runner.xcworkspace` in Xcode and pick your own team in Runner > Signing & Capabilities. Do not commit that change.

#### Without the cable

Once the phone is paired, turn on Connect via network for it in Xcode (Window > Devices and Simulators). It then shows in `flutter devices` as wireless, and the same commands work over Wi-Fi.

#### Personal install script

If the default command does not fit (another app ID because the default one is taken by a teammate's team, a build step, several devices), put your own commands in `scripts/install-app.sh`. The file is git-ignored, so each person has their own. It builds a release, installs it on your phone and launches it:

```bash
scripts/install-app.sh
```

Without that file, use `flutter run -d <device-id> --release` as above.

To create it, copy one of these into `scripts/install-app.sh`, replace the values in `<>`, then run `chmod +x scripts/install-app.sh`.

The default release install, for any phone (iPhone or Android):

```bash
#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/../game"
flutter run -d <device-id> --release
```

An iPhone install with your own app ID, when the default one is taken by a teammate's team:

```bash
#!/usr/bin/env bash
set -euo pipefail

device="<device-id>"
bundle_id="ch.hesso.bowlking.<your-name>"

cd "$(dirname "$0")/../game"
flutter build ios --release --config-only
(
  cd ios
  xcodebuild -workspace Runner.xcworkspace -scheme Runner -configuration Release \
    -destination 'generic/platform=iOS' -derivedDataPath ../build/ios-personal \
    -allowProvisioningUpdates PRODUCT_BUNDLE_IDENTIFIER="$bundle_id" build
)
xcrun devicectl device install app --device "$device" build/ios-personal/Build/Products/Release-iphoneos/Runner.app
xcrun devicectl device process launch --device "$device" "$bundle_id"
```

The device ID comes from `flutter devices`. The app ID stays on the command line: never commit it to the Xcode project.

### Android

Connect the phone and computer to the same Wi-Fi. On the phone, enable Developer options > Wireless debugging > Pair device with pairing code.

From `game/`, pair using the address in that dialog, then enter its code:

```bash
adb pair <phone-ip>:<pairing-port>
```

Return to the Wireless debugging screen. Use its connection port for the commands below, not the pairing port:

```bash
adb connect <phone-ip>:<connection-port>
flutter build apk --debug
adb -s <phone-ip>:<connection-port> install -r build/app/outputs/flutter-apk/app-debug.apk
adb -s <phone-ip>:<connection-port> shell am start -W -n ch.hesso.bowlking/.MainActivity
```

These commands build, send and install the APK, then open BowlKing. `-r` keeps the app's data. Use the Android SDK's `adb`; ports can change between sessions. Checked on a Fairphone 6.

## Play

1. On Home, choose the number of pins and frames, the bumpers and the language, then tap *Start game*.
2. Pick the ball weight, then tap *Throw!*.
3. Hold the phone comfortably and still until the arrow lights up.
4. Turn the phone to point the arrow, then tap *Lock aim*.
5. Swing your arm back, then forward, with a firm grip on the phone. One vibration confirms the throw. Two vibrations mean it wasn't detected: tap *Try again*.
6. Watch the result, then tap *Next ball* or *Next frame*.
7. At the end, tap *Play again* or *Home*.

During the swing, *Cancel* goes back to the throw setup without counting the ball.

## Throw animation preview (dev purposes)

Plays the throw animation alone, outside the game, with sample throws. Run it from `game/`, on any device from `flutter devices`:

```bash
flutter run -d "iPhone 17" -t preview/throw_animation_preview.dart
```

Tap the screen to play the next throw.
