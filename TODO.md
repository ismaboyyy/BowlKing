# TODO

Tasks and open points to go over with the team. Tick the box when an item is done or decided, never delete it.

## Agent rules

- `AGENTS.md` tells the AI agents how to work on the project. `AGENTS-HISTORY.md` is where an agent logs what it did, so it can keep track across sessions.
- Both files stay out of git for now. Each of us tunes our own `AGENTS.md` during the project.
- At the end, we merge our versions into one shared `AGENTS.md` and add it in the last commit, as an example of what a useful one looks like.

## To ask the teachers

- [ ] Does the grading really need the `flutter_clean_architecture` `View`, `Controller` and `Presenter`? If yes, we switch to the full package pattern. Only `app/pages/` changes, `domain`, `data` and `device` stay as they are.
- [ ] We already differ from the course: slide 7 (folder structure) has `<page>_controller.dart`, `<page>_presenter.dart` and `<page>_view.dart` per page, and we have page + cubit + state. Our defense: slide 10 (BLoC pattern) shows a widget plus a cubit per page going through a repository, and slide 8 (MVVM) maps to page = View, Cubit = ViewModel.

## To decide

- [x] Failures that do not block the player are caught with `catch (_)`, which also hides real bugs (a `TypeError`, for example). Switch to `on Exception catch (_)` everywhere in one small PR, or keep it. Files: `audio_cubit.dart`, `locale_cubit.dart`, `home_cubit.dart` (also its `catchError`), `splash_cubit.dart` (`catchError`), `throw_detector_repository_impl.dart`, `resolve_locale.dart`, `play_throw.dart`. Done, except `throw_detector_repository_impl.dart`, where `catch (_)` stays on purpose (an empty sensor stream throws a `StateError`). `haptics_repository_impl.dart` is switched too.
- [x] In `play_throw.dart`, move the vibration step into a private `_vibrate(status)` so `call` reads detect, vibrate, simulate.
- [x] Check whether the visible calibration step and longer sample window make aiming easier on iPhone and Android. Good on the iPhone. Android not tried.
  - Calibration now takes 1,500 ms. On a real Android phone, check the readings arrive within `sensorStartupWindow` (3,000 ms), or Swing says the accelerometer is missing.

### Throw rule: test it on the phones

- [x] Check that confirming the arrow preserves the selected direction through the swing on a real phone.

The trajectory proposal is built (`throw_result.dart`, Throw section of `docs/gameplay.md`), so we can feel it.

- [x] Everyone tests the gameplay on their phone: does it feel fair, do skill and luck balance? Then we confirm the rule or change it. Moved to the user tests.
- [x] Test aiming at isolated side pins with both hands, and compare arrow direction with the resulting trajectory. Moved to the user tests.
- [x] Gutters and bumpers: with bumpers on, the ball stays on the lane and never ends in a gutter. With bumpers off, a drift past the lane edge is a gutter and knocks nothing. Is that the rule we want? The lane has no gutter drawn, so the ball just rolls off the edge: draw one?
- [x] Check the wider aim range near the gutters on a phone, with bumpers on and off. Moved to the user tests.
- [x] Compare backswing and captured follow-through angles on phones with `--dart-define=TRACE_THROW=true` and the Dart logs; decide whether to use the measurement for power. Not for v1: power stays the swing speed. Reopen it if throws feel too alike.
  - Recording stops about 100 to 160 ms after the speed peak, so the logged follow-through reads too low (tried with made-up swings).
  - If it comes back: keep recording after detection, or reward how far back the player swings, which is fully recorded.
  - The `TRACE_THROW` logging is removed from the code.
- [x] Heavy needs a harder swing now: full power at 6, 9 and 12 rad/s (light, medium, heavy), and power scales the chain chance. Try soft and hard swings with each ball on the phones. iPhone 12 forward peaks were 6.3 to 11.4, so heavy rarely gets full power: lower it to 11? Fine as it is, the values stay.
  - A throw counts from 5 rad/s, so the light ball is always between 83% and 100% power. It was always full on those iPhone 12 peaks.
- [x] The balance tests in `throw_result_test.dart` only check orderings. Add a spare rate check if the second ball feels off.
- [x] Check the French of the new `ballLightInfo`, `ballMediumInfo` and `ballHeavyInfo` in `app_fr.arb`.

### Curve (decided: no curve for now)

- The idea, as in Wii bowling: a wrist twist at release spins the ball and makes it curve. No twist goes straight, a twist one way curves left, the other way right.
- We decided against it for now. The throw result only uses the aim, swing speed and ball weight.
- I removed the twist measurement from the debug page. To bring it back, put this in `_describeSwingAngles` (`game/lib/debug/gyro_debug_page.dart`), in the forward swing loop:

```dart
  final (ax, ay, az) = swing.axis;
  var forwardAngle = 0.0;
  var (twistX, twistY, twistZ) = (0.0, 0.0, 0.0);
  for (var i = swing.backswingEnd + 1; i < readings.length; i++) {
    final reading = readings[i];
    final rate = swing.rateOf(reading);
    if (rate <= 0 && forwardAngle > 0) break;
    final seconds = secondsAfter(i);
    forwardAngle += max(rate, 0) * seconds;
    twistX += (reading.x - rate * ax) * seconds;
    twistY += (reading.y - rate * ay) * seconds;
    twistZ += (reading.z - rate * az) * seconds;
  }
  final twist = sqrt(twistX * twistX + twistY * twistY + twistZ * twistZ);

  String degrees(double radians) => '${(radians * 180 / pi).round()}°';
  return 'swing: back ${degrees(backAngle)} | forward ${degrees(forwardAngle)}\n'
      'twist ${degrees(twist)} (x ${degrees(twistX)}, y ${degrees(twistY)}, '
      'z ${degrees(twistZ)})';
```

- On the iPhone 12, with the screen facing the leg, a twist each way showed up as opposite y signs. So the gyroscope gives the size of the twist, but not a reliable left or right for every grip.
- If the curve ever comes back, we need the accelerometer (already in `sensors_plus`) to know where the arm points at release. That way the twist direction means the same thing for every grip and both hands. It changes the architecture, the class diagram, `docs/specs/specs.md` and `docs/gameplay.md`.

### Detection

- [x] Reproduce the reported need for two gestures on iPhone; compare calibration timing and the first backswing and forward peaks before changing thresholds. Dropped: the detection thresholds changed since. Reopen it if two gestures are needed again.
- [x] From which speed (rad/s) does a swing count as a throw? A forward turn of 5 rad/s after a backswing of 3 rad/s (`forwardThreshold`, `backswingThreshold`).
- [x] How long does Swing wait for a throw before "not detected"? 5,000 ms (`swingTimeout`).
- [x] How long can the gyroscope stay silent before we call it missing (on the splash and on Swing)? 3,000 ms at startup (`sensorStartupWindow`), 500 ms during Swing (`readingWindow`).
- [x] What should `ThrowDetection.speed` be? Kept as the peak forward turn rate. Right now it's the peak forward turn rate around the swing axis, in rad/s. Other options: a 0 to 1 strength scaled between the threshold and a max speed, or the average rate over the swing.
- [x] Test `peakSettleWindow` and `peakCaptureWindow` on iPhone and Android: compare measured speed and response delay on soft, strong and uneven swings. Dropped: no problem reported. Reopen it if throws feel slow or the speed feels off.
- [x] Compare a minimum gesture duration and a minimum rotation angle to reject brief spikes without rejecting soft throws. Dropped: no problem reported. Reopen it if accidental throws appear.
- [x] Replay recorded throws and ordinary phone movements in tests before tuning detection thresholds. Dropped: only needed when tuning. Reopen it if we tune again.
- What I saw on the debug page, on an iPhone 12. The gyroscope only sees how the phone turns, not where it moves, so the throw axis depends on the grip.
  - Screen facing the leg: the throw shows on z. Backswing around +5 rad/s, then a forward swing of -9 to -11 rad/s, 650 to 800 ms later.
  - Screen up: the throw moves to x.
  - A tilt to flat turns mostly around y. A sideways swing turns mostly around x.
  - Peak speed is about 9 to 11 rad/s in every case, so speed alone can't tell a throw apart.
- [x] Check relative heading with upright, tilted and screen-up starting grips on iPhone and Android. Fine as it is.
  - The swing axis comes from the backswing (the summed direction of its readings), so a fast wrist turn at release isn't mistaken for the swing. A move that no throw follows is skipped.
  - A throw needs a backswing of at least 3 rad/s around that axis, then a stronger turn the other way, at least 5 rad/s.
  - Both have to happen within 1,200 ms.
  - Why these thresholds, measured on the iPhone 12: backswing peak about 4.5 to 5.5 rad/s, forward peak 6.3 (soft) to 11.4 rad/s, 540 to 800 ms from backswing peak to forward peak.
- [x] Backwards throws are now rejected, as the specs say. Try it on Android and tell the team. Moved to the user tests.
  - The limit: the phone only knows how it turns, not which way the player faces.
  - A possible way:
    - Use the accelerometer (already in `sensors_plus`) to find down.
    - Take the facing direction from the screen at Swing start, when the player looks at it.
    - Track the phone's orientation through the swing.
    - Cost: more code, an architecture change and more tuning.
    - Risk: it rejects good throws if the player turns before swinging.
  - Tried on an iPhone with a temporary version: reading the direction from how the phone is held at Lock aim was mostly correct. Still to note which swings and grips came out wrong, and to try Android.
  - Only a clearly backwards swing is rejected. A sideways swing still counts.
  - Works on the iPhone. Still to try normal, backwards and sideways swings with both hands on Android, and to tell the team.
  - On Android too, check that bringing the arm back after a backwards swing does not count as a throw.
  - From the review on PR 25: a reading after the swing window can reject a sideways throw. Limit the direction check to the forward swing. Fixed with a test.
  - From the review on PR 25: when a swing is rejected late, the power bar keeps its speed and can hide a weaker retry. Send the reset. Fixed with a test.
  - Tried those two fixes on the iPhone, a sideways throw and the power bar: both fine.

### Bowling animation

- [x] The reference's pin shadow and spark scatter aren't drawn as such. The impact burst below takes the spark's place.
- [x] Juice pass: an experiment Justin asked for, beyond the reference animation. Dropped, nothing more to do.
  - Release pop (ball 1.18× then settles), a 3-ball trail, and at impact a lane shake plus a teal and coral burst (none on a gutter).
  - Knocked pins hop as they fall with a snappier start, standing neighbors wobble and settle.
  - Values are named constants in `throw_animation.dart`.
  - Keep it or go back? The version before is in the session scratchpad (`before-juice/`). Confirm with the team, then describe it in `docs/architecture.md`.
- [x] Knocked pins fade out by 92% instead of the reference's 94%, so the back row (3 rows × 70 ms later) is gone when the animation ends. Kept at 92% on purpose.
- [x] Lane proportions in `lane_drawing.dart` (surface widths, pin deck position, row gap, pin and ball sizes) are drafts matched by eye to the Result screenshot. Check them on the phone, and against `LaneView` on Home and Throw setup.
- [x] Those proportions live in `lane_drawing.dart` and not in `app/theme`, since they're the geometry of one drawing and not design tokens. Is the team fine with that?
- [x] Vibration when the ball hits the pins.
  - Built as `HapticsRepository.hitPins()`: one short knock when the ball reaches the pins, called by the Result view like the pin hit sound. Nothing when no pin falls. Docs and class diagram updated.

## To check

- [x] The pin knock vibration (100 ms, full strength) next to the throw buzz (200 ms): does it read as an impact and not as a second buzz? Try on the iPhone and the Fairphone. It works.
- [x] MISS! has the same look as GUTTER!, and `no-pins.mp3` plays for both. Another look or sound for MISS!? Good as it is.
- [x] Throw strength bar on a real swing: the bar only moves once the swing counts as a throw, so it starts at about half and glides. Check the feel on both phones, with each ball weight. On Result it fills from empty over a short time: too slow or too fast? Moved to the user tests.
- [x] The Swing, aim confirmed and Result screenshots in `docs/design/screens/` no longer match the strength bar, and there is none for MISS!. Replace them? Not needed, the screenshots stay as they are.
- [x] Fairphone 6 startup: the first launch while locked and a foreground retry showed No motion sensor. Another cold launch reached Home with the real sensor. Android lists the gyroscope and sensor privacy is disabled. Check whether the first reading misses the startup timeout in debug mode before changing detection.
- [x] Android taps now use a short vibration independent of the touch feedback setting, at Jean-Nicolas's request. The draft duration and amplitude are named in `vibration_data_source.dart`; check the feel on the Fairphone against the native iOS tick.
- [x] Matching tap strength: the Fairphone reports no amplitude control and plays the requested tap at default strength. At Jean-Nicolas's request, I halved the Android tap duration to soften it toward the native iOS tick. Compare the feel on both phones; identical physical intensity cannot be guaranteed.
- [x] Before coding: the record pattern syntax for `ThrowOutcome` (`case (status: ..., result: final result?)`) in the current Dart docs.
- [x] On a real Android phone: what `sensors_plus` does when the sensor dies without an error. Tune the no-reading window there. Dropped: a silent gyroscope is already reported missing after `readingWindow`, with a test.
- [x] iOS motion permission: `sensors_plus` docs say `NSMotionUsageDescription` is needed in `Info.plist` since 6.0.0, ours has none. Check on the iPhone that the sensors still work, and whether the key is needed for accelerometer and gyroscope only.
- [x] Axes and units: `sensors_plus` does not document if Android and iOS share the same axis signs and rad/s. Throw aim uses gravity and gyroscope on both, so test an aim and a swing on iPhone and Android side by side.

## Other stuff

- [x] Look at the three rendered diagrams in `docs/diagrams/`. The syntax passes the PlantUML check, but nobody has looked at the pictures yet.
- [x] Diagram layout nits, all three render fine and read well. Change the `.puml` files only with the team's OK. Kept as they are.
  - State diagram: the `startGame()` label lands next to the Game finished to Game over line, though it belongs to Home to Game. Long Home to Game edge crosses its own labels.
  - Architecture diagram: the `tap feedback` label floats between the presentation and domain layers. Several edges run long across the whole picture.
- [x] Rename the GitHub repo: MU_AdMoApp -> MA_AdMoApp.
- [x] PR screenshots: drop the English and French pair per screen, one language is enough? Changes the Pull requests rule in `AGENTS.md`. The FR text is still checked in the ARB files.
  - Done: one screenshot per screen, in English unless the change is about a language. `AGENTS.md`, `.github/pull_request_template.md` and `CONTRIBUTING.md` are updated.
- [x] Add a PR template (`.github/pull_request_template.md`) with the screenshot table and the checklist from the Definition of done.
- [x] Do one pass over all the French in `app_fr.arb` with the team. The per-screen checks below are listed one by one, a single read-through would be quicker.
- [x] `OutlinedText` sizes are drafts picked by eye (`docs/design/design.md` has no value): hero outline 6, button outline 2, shadow 4 below (`AppSizes`). Compare with the screenshots once a screen uses them, then write the values in `docs/design/design.md`.
- [ ] Before v1: one quality pass over the whole app.
  - [ ] Code quality: layers, naming, file and function sizes, duplicated widgets, `const`.
    - Get `chore/todo-cleanup` onto main, it has code fixes main lacks.
    - Done: split `detectThrow` and the three longest `build()` methods.
    - After v1: `_findSwing`, `throwBall` and a few `build()` and paint methods are still long. `throw_animation.dart` and `no_motion_sensor_page.dart` are over 300 lines.
    - Done: the top bar and bottom card placement is shared (`TopSlot`, `BottomSlot`).
    - Done: removed the follow-through trace, not used for v1.
    - Done: added the 4 missing `const`.
    - One more `const` is missing in `preview/game_over_preview.dart`.
    - Done: updated `flutter_bloc` and `bloc_test`.
    - Decide: the storage calls have a timeout in the data source and again above it. Keep one?
  - [ ] Comment quality: delete comments the code makes clear, check the section labels and the `TODO`s in `lib` and `test`.
    - Done, detection files included. On `chore/todo-cleanup`, reaches main with its PR.
  - [ ] Write user tests: have people outside the team play it on their phones and note what confuses them.
    - Gameplay: does it feel fair, do skill and luck balance? Then confirm the throw rule or change it.
    - Aim at isolated side pins with both hands: does the ball follow the arrow?
    - Aim near the gutters, with bumpers on and off.
    - Throw strength bar on both phones, with each ball weight. Is the fill on Result too slow or too fast?
    - Backwards throws on Android, with both hands: normal, backwards and sideways swings, and bringing the arm back after a backwards one. On any phone, check the strength bar after a rejected swing. Tell the team about the new rule.
  - [ ] Documentation: `docs/`, `README.md` and `CONTRIBUTING.md` match what the app does now.
  - [x] Coherence between architecture and code: `docs/architecture.md` and the diagrams against the real layers, Cubits and repositories.
- [x] The iPad is locked to portrait too. Without `UIRequiresFullScreen`, App Store validation may ask for every iPad orientation. Only matters if we ship on iPad.

### Splash and No motion sensor

- [x] Audio is wired: the jingle starts when the splash logo appears, then `background.mp3` loops and pauses in the background. No motion sensor plays its sound, and Home plays the chip and button sounds. The throw, Result, Swing and Game over sounds wait for their screens (`Sound` already has them). The jingle lasts 2,088 ms and I made the logo stay 2,300 ms, so it leaves just after the jingle ends. To check on a real phone: the silent switch mutes everything.
- [x] Volumes: the effects are at 0.4 and the music at 1, picked by ear on the simulator (`soundVolume` and `musicVolume`, from 0 to 1). We need to tune them together on a real phone.
- [x] The No motion sensor animation plays once and holds on the stamped frame (Justin's call). The reference loops and fades the stamp out, for review only.
- [x] Idle animation after the stamp lands: Justin asked for it, beyond the reference.
  - The stamp pulses 1 to 1.06 every 1,600 ms.
  - The phone sways ±6° every 3,200 ms from upright, starting 1,000 ms after the stamp lands.
  - The glow behind the title brightens and dims every 4,000 ms, from 10% to 60% toward white (`GlowBackground(pulsing: true)`, off by default). A first try at 25% to 45% was too faint to see.
  - The glow radius also pulses, 0.5 to 0.9 (rest 0.7). Its bright center sits behind the title, so only a growing edge reads.
- [x] Title wave and moving stripes, both Justin's request. Both are drafts.
  - `WaveText` runs a bump over the title letters left to right: first wave after 2,500 ms, then each letter goes 1 to 1.15 over 400 ms, 50 ms apart, with a 900 ms pause.
  - `CandyCard(moving: true)` slides its stripes one pair every 2,000 ms.
  - `WaveText` draws each letter alone, so the font's kerning is lost.
  - Open: `WaveText` on the Game over title too? Swing and Throw not detected have it. Which cards move? Once decided, describe it in `docs/design/design.md` (and `GlowBackground`) and add the motion to the animation reference. Tune the draft values on the phone.
- [x] Draft sizes picked by eye from the screenshots, in `AppSizes`: title outline 3, card stripe width 6, card padding 20, card shadow 6 below, gaps 16 and 32, splash logo width 260, phone icon 76 × 140. The phone drawing, the ghost rings and the stamp sizes are named constants in `no_motion_sensor_page.dart`. Compare on the phone, then write the design ones in `docs/design/design.md`.
- [x] `CandyCard` shadow is ink at 25% opacity so it reads as a darker shade on any background. Confirm against Home and Game over once they exist.
- [x] `GlowBackground`: top of the gradient halfway from `teal500` to `teal700`, glow in the middle of the screen on every page. The No motion sensor and Throw not detected screenshots show it higher (about 40%), they stay as they are. Check on the phone that it still reads well.
- [x] `FakeThrowDetectorRepository` draft values: a fake swing ends after 1,000 ms at 9 rad/s (`fakeSwingTime`, `fakeSwingSpeed`). Tune when Swing is built.
- [x] Splash to Home or No motion sensor fades in 500 ms (Justin's call, replaces the default slide). Draft duration.
- [x] `body` is 20 (Justin's call after trying it), same as `heading`. Check on Throw setup that body text and headings still read as different.
- [x] Tried and removed (Justin's call): tilting the No motion sensor title (4° left, 2° right, 1° right). It looked bad, titles stay straight.
- [x] The splash logo exit plays the reveal backward (Justin asked), instead of the reference's fade with a slight zoom. After a look on the phone: 500 ms of black first, the reveal takes 440 ms (was 280 ms), the logo holds 600 ms. Total 2,460 ms (was 2,000 ms, the jingle is 2,090 ms).
- [x] The native launch screen stays plain black (Justin confirmed). Android 12+ shows the app icon on it anyway, and we accept that.
- [x] Vibration on No motion sensor: Justin asked, for a later version, not implemented.
  - My recommendation: none. Vibrations mean throw feedback (one buzz detected, two not detected), the player is looking at the screen here, and `no-motion-sensor.mp3` already marks the moment.
  - If we want it: one short sharp tap when the stamp lands, never two pulses (that reads as "throw not detected"). Cost: a `HapticsRepository` method, `docs/specs/specs.md` and `docs/design/design.md` (Touch feedback), a test.
- [x] The splash screenshot hides the status bar but the app shows it (white on black). Hide it on the splash only, or keep it?
- [x] No motion sensor no longer scrolls on small phones. When the content is taller than the screen (iPhone SE, large text), the whole page scales down. Check on a real SE that the message is still easy to read.
- `flutter_native_splash:create` re-indents `Info.plist` and `AndroidManifest.xml` and removes `android:screenOrientation="portrait"`. I restored both files to their committed versions, since the generator changed nothing they need. Do the same each time the generator runs.

## Local Android setup

- [x] Old generated directories under `game/build` had the read-only attribute in this OneDrive workspace. Gradle could not clean assets or Kotlin classes. I cleared that attribute only on generated build directories before retrying Home compilation. Check whether OneDrive sets it again.
- [x] During Home review the emulator closed before the first capture. A retry with `-gpu software -no-snapshot` and Flutter's `--enable-software-rendering --no-enable-impeller` displayed Home. The cause is still unknown; compare a normal launch before keeping this workaround. Flutter warns that opting out of Impeller is deprecated.
- [x] Follow-up on this computer: software rendering was too slow. `-gpu host -feature -Vulkan -no-snapshot -no-boot-anim` uses the NVIDIA RTX 3060, confirmed in emulator logs. Home displays with Flutter's `--no-enable-impeller`, without `--enable-software-rendering`. A default Flutter launch stayed blank. Check this workaround again after emulator or Flutter updates; the Impeller opt-out is deprecated.
- [x] Android compilation on Windows failed while closing Kotlin incremental caches for four plugins. Temporary environment variables did not help. Direct Gradle options `-Pkotlin.incremental=false -Pkotlin.compiler.execution.strategy=in-process` produced the debug APK. Decide whether to keep this local workaround or investigate the cache failure before changing shared build settings.
- [x] The new `bowlking_pixel` emulator stopped during its first launch. A retry with `-no-snapshot -gpu software` completed boot. Confirm whether software graphics are needed on this computer.

## Home screen

- [x] Home uses a teal Start game button to match the screenshot, confirmed by Jean-Nicolas. Home opens directly until the splash work is available. Shared components and locale repositories are built here. Audio stays postponed as already noted above.
- [x] On narrow phones, ten frame choices cannot fit in one row with the minimum touch target. Home wraps the choices, usually into two rows of five, and uses one row when there is enough width. Check this layout with the team on the emulator.
- [x] GitHub branch and PR overlap could not be checked: the gh CLI is not available in the terminal. Check before merging the Home work.
- [x] First emulator capture: the animation's pin scale was too large for Home and overlapped the logo. LaneView now scales and spaces pins for the static view without changing LaneDrawing. Home dimensions and press feedback timings are drafts matched to the screenshot; confirm them on a phone.
- [x] The settings card lost its bottom border on the iPhone 17 Pro simulator: Home's minimum height was 800 but the safe area is only about 778, so the bottom scrolled out of view. I lowered it to 700 (iPhone 16 has about 759, 13 mini about 728). Check on a real phone, and with large system text.
- [x] No screen scrolls anymore (design.md). On screens shorter than 700, Home is drawn at 700 and scaled down as a whole, so on the SE the tap targets end up around 44 instead of 48. Check on a real SE that the chips are still easy to hit.
- [x] Home motion is a draft I picked, nothing in the screenshots or animations.css: logo pop 600 ms to 1.18×, logo tilt ±3° every 3,200 ms, Start game pulse to 1.04× every 1,600 ms, chip pop to 1.1× in 200 ms, card stripes sliding. Check on a phone that it doesn't feel too busy.
- [x] With the Result lane on Home (pins at real size), the lane top is at 31% so the logo has room, and the front pins sit behind the top of the settings card. Check on the phones, SE included.
- [x] The lane is now 4 pin spacings wide (was 3.6), so the outer pins stand clear of the bumpers. The throw rule uses the same width, so a drifting ball misses a bit more often: part of the gameplay test.
- [x] The Lane guides setting is now Bumpers (FR "Barrières"): we dropped the aiming lines. `docs/specs/specs.md` is updated. `specs.pdf` is fine as it is, and so is the Home screenshot.
- [x] The saved key changed from `laneGuides` to `bumpers`, so a choice saved before resets to on once.
- [x] Check the French `Barrières`.

## Throw setup screen

- [x] Check the grip instruction on a small real phone.
- [x] Check the French: `Lancer`, `Poids de la boule`, `Légère`, `Moyenne`, `Lourde`, `Lance !`, `Accueil`, `Quitter la partie ?`, `Ton score sera perdu.`, `Continuer`.
- [x] Try the quit dialog on the phone once Result can throw a ball.
- [x] Check the 10 scorecard cells stay readable on a narrow Android (they shrink below about 370 wide).
- [x] Tune on the phone: lane size, cells, ball dot, weight text size, dialog dimming (`game_sizes.dart`).
- [x] Save the last ball weight in preferences? Not for now, it always starts on Medium.
- [x] Update the Throw setup screenshot: no dotted line or diamonds, frame numbers, Home chip, weight line, `Frame 1 : Ball 1`. Not needed, the screenshots stay as they are.

## Swing screen

- [x] Check the French of `swingGrip`, `aimCalibrating`, `aimReady`, `aimLeft`, `aimRight`, `swingMessage` and `cancel`.
- [x] Test calibration when the phone moves too early; compare heading drift and aiming range with gentle and strong throws.
- [x] Check whether fast aiming rotations trigger a throw before the arm swing.
- [x] Check the lane arrow placement and power bar scale on iPhone and Android.
- [x] On a real phone: one buzz on a detected throw, two on a missed one, a gyroscope lost mid-swing shows No motion sensor, the swing-start sound with the silent switch.
- [x] The buzzes failed on iOS (Core Haptics error -4823, a 0 ms buzz), fixed by sending intensities with the pattern. The error is gone from the iPhone logs. Still to feel on the iPhone, and to check on Android that the buzzes still work.
- [x] After the last ball, Final score leads to an empty placeholder until Game over exists.

## Result screen

- [x] Check the French of `nextBall`, `nextFrame`, `finalScore` and `gutter` in `app_fr.arb`. STRIKE and SPARE stay in English, as in French bowling.
- [x] Hero text place (`_place` in `hero_pop.dart`) and size picked by eye, no screenshot shows it. Check on the phone.
- [x] The Result screenshot has no bumpers. With bumpers on, the lane shows them: update the screenshot? Not needed.

## Throw not detected screen

- [x] Check the French of `notDetectedTitle`, the three `notDetectedTip` keys and `tryAgain` in `app_fr.arb`.
- [x] The tips differ from the screenshot on purpose (clearer, and a backwards swing counts). Update the screenshot? Not needed.
- [x] The motion lines beside the phone are gone (Justin's call), the screenshot still shows them. Not needed.
- [x] Draft sizes picked by eye from the screenshot (`GameSizes`): badge 30, row gap 12, dash 6. The "?" uses the `title` size, a bit smaller than the screenshot's. Tune on the phone.
- [x] No Home or quit button here (none in the screenshot): the only way out of a missed throw is to throw again. Is that fine?
