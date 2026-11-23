# BowlKing

Mobile bowling game in Flutter, made for the MA_AdMoApp course.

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

### Android

TODO: document how to run on an Android emulator and a real device, and check that the app builds for Android.

## Throw animation preview

Plays the throw animation alone, outside the game, with sample throws. Run it from `game/`, on any device from `flutter devices`:

```bash
flutter run -d "iPhone 17" -t preview/throw_animation_preview.dart
```

Tap the screen to play the next throw.
