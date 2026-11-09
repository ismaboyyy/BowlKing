# TODO

Questions and open points to go over with the team.

## Agent rules

- `AGENTS.md` tells the AI agents how to work on the project. `AGENTS-HISTORY.md` is where an agent logs what it did, so it can keep track across sessions.
- Both files stay out of git for now. Each of us tunes our own `AGENTS.md` during the project.
- At the end, we merge our versions into one shared `AGENTS.md` and add it in the last commit, as an example of what a useful one looks like.

## To ask the teachers

- Does the grading really need the `flutter_clean_architecture` `View`, `Controller` and `Presenter`? If yes, we switch to the full package pattern. Only `app/pages/` changes, `domain`, `data` and `device` stay as they are.
- We already differ from the course: slide 7 (folder structure) has `<page>_controller.dart`, `<page>_presenter.dart` and `<page>_view.dart` per page, and we have page + cubit + state. Our defense: slide 10 (BLoC pattern) shows a widget plus a cubit per page going through a repository, and slide 8 (MVVM) maps to page = View, Cubit = ViewModel.

## To decide

Do a gyroscope test on a real phone first, then write the answers in a new Throw section of `docs/gameplay.md`.

- Write that Throw section once the team agrees on the trajectory proposal, and before Result is built. Keep it to what the player feels: a throw is a swing back then forward with any grip, and what decides the pins (speed range, ball weight, luck spread), with the final numbers. How detection works stays in `docs/architecture.md`.

- Should we also use the accelerometer, on top of the gyroscope? Let's decide once the first version of the game is playable.

### Throw result

- How do swing speed and ball weight decide which pins fall?
- Can the player aim? The spec says "trajectory" but Throw setup has no aim control.
- How much luck is there? Does the same swing always knock the same pins, or is there some randomness, and how much?
- Should we add a power bar that shows the "energy" of the throw? It would help the player understand how hard they threw. It's not in `docs/specs.md` or the screenshots yet. Where would it go: live on Swing, or on Result after the throw? It would need `speed` as a 0 to 1 strength (see Detection).
- Which `ThrowResult` fields feed `ballLine` in the `ThrowAnimation` contract (`docs/architecture.md`, Throw animation)? Depends on the trajectory proposal below. The placeholder ignores `ballLine`, so Result is not blocked.

### Trajectory proposal: skill shrinks the luck

Justin likes it, the team still has to confirm.

- `simulateThrow` computes the trajectory. The player does not aim and the ball does not curve.
- The ball starts in the middle of the lane (the dotted line on Throw setup) and drifts left or right in a straight line.
- The side is random, because the gyroscope can't tell left from right for every grip (see Curve below).
- What the gyroscope decides is how wide the random spread is:
  - Speed: in a good range the spread is small, too soft or too hard and it grows.
  - Wobble: how far the phone turns off the swing axis during the forward swing, in degrees, size only. Clean swing, small spread. Wobbly swing, large spread.
  - Follow-through (forward angle against back angle): skipped for now. Add it if throws feel too alike.
- A heavier ball drifts less and knocks more pins over on impact.
- The pins on the ball's line fall, and they can take their neighbors down.
- Draft numbers, to tune on the phone:
  - Good speed range: 7 to 10 rad/s. Measured throws go from 6.3 (soft) to 11.4.
  - Clean wobble under 20°, wobbly over 45°. Not measured yet. The debug page that showed `wobble` is gone. I kept a copy outside the repo (session scratchpad), but it needs the old public helpers of `throw_detection.dart` to compile.
  - Spread from 1/8 of the lane width (clean throw, good speed) to 1/2 (worst throw).
- The cost: `ThrowDetection` gets a `wobble` field next to `speed`, so we update the class diagram, `docs/gameplay.md` (Throw rules) and the tests. The code lands with `ThrowResult` and `simulateThrow` in Result.
- `docs/specs.md` says "trajectory", so this fits. The lane guides only show the middle line, they don't aim.

### Curve (decided: no curve for now)

- The idea, as in Wii bowling: a wrist twist at release spins the ball and makes it curve. No twist goes straight, a twist one way curves left, the other way right.
- We decided against it for now. The throw result only uses swing speed and ball weight, as in `docs/specs.md`.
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
- If the curve ever comes back, we need the accelerometer (already in `sensors_plus`) to know where the arm points at release. That way the twist direction means the same thing for every grip and both hands. It changes the architecture, the class diagram, `docs/specs.md` and `docs/gameplay.md`.

### Detection

- From which speed (rad/s) does a swing count as a throw?
- How long does Swing wait for a throw before "not detected"?
- How long can the gyroscope stay silent before we call it missing (on the splash and on Swing)?
- What should `ThrowDetection.speed` be? Right now it's the peak forward turn rate around the swing axis, in rad/s. Other options: a 0 to 1 strength scaled between the threshold and a max speed, or the average rate over the swing.
- `detectThrow` stops at the first reading that makes the swing a throw, so `speed` can be lower than the real peak. Should it wait until the rate starts to fall?
- What I saw on the debug page, on an iPhone 12. The gyroscope only sees how the phone turns, not where it moves, so the throw axis depends on the grip.
  - Screen facing the leg: the throw shows on z. Backswing around +5 rad/s, then a forward swing of -9 to -11 rad/s, 650 to 800 ms later.
  - Screen up: the throw moves to x.
  - A tilt to flat turns mostly around y. A sideways swing turns mostly around x.
  - Peak speed is about 9 to 11 rad/s in every case, so speed alone can't tell a throw apart.
- The rule in `evaluateSwing` today works with any grip and either hand, so players get no grip instructions.
  - The swing axis comes from the backswing (the summed direction of its readings), so a fast wrist turn at release isn't mistaken for the swing. A move that no throw follows is skipped.
  - A throw needs a backswing of at least 3 rad/s around that axis, then a stronger turn the other way, at least 5 rad/s.
  - Both have to happen within 1,200 ms.
  - Still to confirm with more throws, other grips and both hands.
  - Why these thresholds, measured on the iPhone 12: backswing peak about 4.5 to 5.5 rad/s, forward peak 6.3 (soft) to 11.4 rad/s, 540 to 800 ms from backswing peak to forward peak.
- Justin decided: no backwards check. A sideways or backwards swing counts as a throw, and only a swing with no throw motion before the timeout is "not detected". `docs/specs.md` and `docs/architecture.md` (Throw detection) say so. We still have to tell the team.
  - The limit: the phone only knows how it turns, not which way the player faces.
  - The option we didn't take, in case it comes back:
    - Use the accelerometer (already in `sensors_plus`) to find down.
    - Take the facing direction from the screen at Swing start, when the player looks at it.
    - Track the phone's orientation through the swing.
    - Cost: more code, an architecture change and more tuning.
    - Risk: it rejects good throws if the player turns before swinging.

### Bowling animation

- Hero text pop (STRIKE!, SPARE!, GUTTER!) is left out until `HeroText` and the fonts exist (Result). `onHeroShown` already fires at the pop time (44%).
- The reference's pin shadow and spark scatter aren't drawn as such. The impact burst below takes the spark's place.
- Juice pass: an experiment Justin asked for, beyond the reference animation.
  - Release pop (ball 1.18× then settles), a 3-ball trail, and at impact a lane shake plus a teal and coral burst (none on a gutter).
  - Knocked pins hop as they fall with a snappier start, standing neighbors wobble and settle.
  - Values are named constants in `throw_animation.dart`.
  - Keep it or go back? The version before is in the session scratchpad (`before-juice/`). Confirm with the team, then describe it in `docs/architecture.md`.
- Knocked pins fade out by 92% instead of the reference's 94%, so the back row (3 rows × 70 ms later) is gone when the animation ends.
- Lane proportions in `lane_drawing.dart` (surface widths, pin deck position, row gap, pin and ball sizes) are drafts matched by eye to the Result screenshot. Check them on the phone, and against `LaneView` on Home and Throw setup.
- Those proportions live in `lane_drawing.dart` and not in `app/theme`, since they're the geometry of one drawing and not design tokens. Is the team fine with that?
- Vibration when the ball hits the pins: Justin asked for it, not implemented.
  - Risk: add the single buzz of a detected throw and you get two vibrations per throw, which is easy to read as "not detected" (two buzzes). It has to feel clearly different: a short sharp knock, not a buzz. Nothing on a gutter.
  - Where: `HapticsRepository.hitPins()` next to `confirmThrow()` and `rejectThrow()`, called by the Result view in `onPinsReached`, like the pin hit sound. Swing and Result.
  - Docs to update once decided: `docs/specs.md` and `docs/gameplay.md` (when it vibrates), `docs/design/design.md` (Touch feedback: how it differs from the throw buzzes), `docs/architecture.md` and the class diagram (`hitPins()`).
  - To try the feel first: call `HapticFeedback.heavyImpact()` in `onPinsReached`, in the preview only.

## To check

- Fairphone 6 startup: the first launch while locked and a foreground retry showed No gyroscope. Another cold launch reached Home with the real sensor. Android lists the gyroscope and sensor privacy is disabled. Check whether the first reading misses the startup timeout in debug mode before changing detection.
- Android taps now use a short vibration independent of the touch feedback setting, at Jean-Nicolas's request. The draft duration and amplitude are named in `vibration_data_source.dart`; check the feel on the Fairphone against the native iOS tick.
- Matching tap strength: the Fairphone reports no amplitude control and plays the requested tap at default strength. At Jean-Nicolas's request, I halved the Android tap duration to soften it toward the native iOS tick. Compare the feel on both phones; identical physical intensity cannot be guaranteed.
- Before coding: the record pattern syntax for `ThrowOutcome` (`case (status: ..., result: final result?)`) in the current Dart docs.
- On a real Android phone: what `sensors_plus` does when the sensor dies without an error. Tune the no-reading window there.

## Other stuff

- Look at the three rendered diagrams in `docs/diagrams/`. The syntax passes the PlantUML check, but nobody has looked at the pictures yet.
- Rename the GitHub repo: MU_AdMoApp -> MA_AdMoApp.
- `OutlinedText` sizes are drafts picked by eye (`docs/design/design.md` has no value): hero outline 6, button outline 2, shadow 4 below (`AppSizes`). Compare with the screenshots once a screen uses them, then write the values in `docs/design/design.md`.
- The iPad is locked to portrait too. Without `UIRequiresFullScreen`, App Store validation may ask for every iPad orientation. Only matters if we ship on iPad.

### Splash and No gyroscope

- Audio is wired: the jingle starts when the splash logo appears, then `background.mp3` loops and pauses in the background. No gyroscope plays its sound, and Home plays the chip and button sounds. The throw, Result, Swing and Game over sounds wait for their screens (`Sound` already has them). The jingle lasts 2,088 ms and I made the logo stay 2,300 ms, so it leaves just after the jingle ends. To check on a real phone: the silent switch mutes everything.
- Volumes: the effects are at 0.4 and the music at 1, picked by ear on the simulator (`soundVolume` and `musicVolume`, from 0 to 1). We need to tune them together on a real phone.
- The No gyroscope animation plays once and holds on the stamped frame (Justin's call). The reference loops and fades the stamp out, for review only.
- Idle animation after the stamp lands: Justin asked for it, beyond the reference.
  - The stamp pulses 1 to 1.06 every 1,600 ms.
  - The phone sways ±6° every 3,200 ms from upright, starting 1,000 ms after the stamp lands.
  - The glow behind the title brightens and dims every 4,000 ms, from 10% to 60% toward white (`GlowBackground(pulsing: true)`, off by default). A first try at 25% to 45% was too faint to see.
  - The glow radius also pulses, 0.5 to 0.9 (rest 0.7). Its bright center sits behind the title, so only a growing edge reads.
- Title wave and moving stripes, both Justin's request. Both are drafts.
  - `WaveText` runs a bump over the title letters left to right: first wave after 2,500 ms, then each letter goes 1 to 1.15 over 400 ms, 50 ms apart, with a 900 ms pause.
  - `CandyCard(moving: true)` slides its stripes one pair every 2,000 ms.
  - `WaveText` draws each letter alone, so the font's kerning is lost.
  - Open: `WaveText` on every screen title (Throw not detected, Swing, Game over) or only here? Which cards move? Should Throw not detected pulse its glow too? Once decided, describe it in `docs/design/design.md` (and `GlowBackground`) and add the motion to the animation reference. Tune the draft values on the phone.
- Draft sizes picked by eye from the screenshots, in `AppSizes`: title outline 3, card stripe width 6, card padding 20, card shadow 6 below, gaps 16 and 32, splash logo width 260, phone icon 76 × 140. The phone drawing, the ghost rings and the stamp sizes are named constants in `no_gyroscope_page.dart`. Compare on the phone, then write the design ones in `docs/design/design.md`.
- `CandyCard` shadow is ink at 25% opacity so it reads as a darker shade on any background. Confirm against Home and Game over once they exist.
- `GlowBackground`: top of the gradient halfway from `teal500` to `teal700`, glow centered at 37% of the height. Throw not detected shows the glow at the same height.
- `FakeThrowDetectorRepository` draft values: a fake swing ends after 1,000 ms at 9 rad/s (`fakeSwingTime`, `fakeSwingSpeed`). Tune when Swing is built.
- The phone icon is private to `NoGyroscopePage`, but Swing and Throw not detected draw the same phone. Extract it to `app/widgets/` when Swing is built.
- Splash to Home or No gyroscope fades in 500 ms (Justin's call, replaces the default slide). Draft duration.
- `body` is 20 (Justin's call after trying it), same as `heading`. Check on Throw setup that body text and headings still read as different.
- Tried and removed (Justin's call): tilting the No gyroscope title (4° left, 2° right, 1° right). It looked bad, titles stay straight.
- The splash logo exit plays the reveal backward (Justin asked), instead of the reference's fade with a slight zoom. After a look on the phone: 500 ms of black first, the reveal takes 440 ms (was 280 ms), the logo holds 600 ms. Total 2,460 ms (was 2,000 ms, the jingle is 2,090 ms).
- The native launch screen stays plain black (Justin confirmed). Android 12+ shows the app icon on it anyway, and we accept that.
- Vibration on No gyroscope: Justin asked, for a later version, not implemented.
  - My recommendation: none. Vibrations mean throw feedback (one buzz detected, two not detected), the player is looking at the screen here, and `no-gyroscope.mp3` already marks the moment.
  - If we want it: one short sharp tap when the stamp lands, never two pulses (that reads as "throw not detected"). Cost: a `HapticsRepository` method, `docs/specs.md` and `docs/design/design.md` (Touch feedback), a test.
- The splash screenshot hides the status bar but the app shows it (white on black). Hide it on the splash only, or keep it?
- No gyroscope no longer scrolls on small phones. When the content is taller than the screen (iPhone SE, large text), the whole page scales down. Check on a real SE that the message is still easy to read.
- `flutter_native_splash:create` re-indents `Info.plist` and `AndroidManifest.xml` and removes `android:screenOrientation="portrait"`. I restored both files to their committed versions, since the generator changed nothing they need. Do the same each time the generator runs.

## Local Android setup

- Old generated directories under `game/build` had the read-only attribute in this OneDrive workspace. Gradle could not clean assets or Kotlin classes. I cleared that attribute only on generated build directories before retrying Home compilation. Check whether OneDrive sets it again.
- During Home review the emulator closed before the first capture. A retry with `-gpu software -no-snapshot` and Flutter's `--enable-software-rendering --no-enable-impeller` displayed Home. The cause is still unknown; compare a normal launch before keeping this workaround. Flutter warns that opting out of Impeller is deprecated.
- Follow-up on this computer: software rendering was too slow. `-gpu host -feature -Vulkan -no-snapshot -no-boot-anim` uses the NVIDIA RTX 3060, confirmed in emulator logs. Home displays with Flutter's `--no-enable-impeller`, without `--enable-software-rendering`. A default Flutter launch stayed blank. Check this workaround again after emulator or Flutter updates; the Impeller opt-out is deprecated.
- Android compilation on Windows failed while closing Kotlin incremental caches for four plugins. Temporary environment variables did not help. Direct Gradle options `-Pkotlin.incremental=false -Pkotlin.compiler.execution.strategy=in-process` produced the debug APK. Decide whether to keep this local workaround or investigate the cache failure before changing shared build settings.
- The new `bowlking_pixel` emulator stopped during its first launch. A retry with `-no-snapshot -gpu software` completed boot. Confirm whether software graphics are needed on this computer.

## Home screen

- Home uses a teal Start game button to match the screenshot, confirmed by Jean-Nicolas. Home opens directly until the splash work is available. Shared components and locale repositories are built here. Audio stays postponed as already noted above.
- On narrow phones, ten frame choices cannot fit in one row with the minimum touch target. Home wraps the choices, usually into two rows of five, and uses one row when there is enough width. Check this layout with the team on the emulator.
- GitHub branch and PR overlap could not be checked: the gh CLI is not available in the terminal. Check before merging the Home work.
- First emulator capture: the animation's pin scale was too large for Home and overlapped the logo. LaneView now scales and spaces pins for the static view without changing LaneDrawing. Home dimensions and press feedback timings are drafts matched to the screenshot; confirm them on a phone.
- The settings card lost its bottom border on the iPhone 17 Pro simulator: Home's minimum height was 800 but the safe area is only about 778, so the bottom scrolled out of view. I lowered it to 700 (iPhone 16 has about 759, 13 mini about 728). Check on a real phone, and with large system text.
- No screen scrolls anymore (design.md). On screens shorter than 700, Home is drawn at 700 and scaled down as a whole, so on the SE the tap targets end up around 44 instead of 48. Check on a real SE that the chips are still easy to hit.
- Home motion is a draft I picked, nothing in the screenshots or animations.css: logo pop 600 ms to 1.18×, logo tilt ±3° every 3,200 ms, Start game pulse to 1.04× every 1,600 ms, chip pop to 1.1× in 200 ms, card stripes sliding. Check on a phone that it doesn't feel too busy.
- Lane guides now also show bumpers, and gameplay.md says the ball can't end in a gutter with them on. The throw result doesn't exist yet, so nothing enforces it: Result has to handle it (TODO in `game_settings.dart`). Also, specs.pdf is now behind specs.md.

## Throw setup screen

- Check the French: `Lancer`, `Poids de la boule`, `Légère`, `Moyenne`, `Lourde`, `Lance !`, `Accueil`, `Quitter la partie ?`, `Ton score sera perdu.`, `Continuer`.
- Check the weight lines in both languages. They assume a heavier ball drifts less and knocks more pins: update them if the throw rule changes.
- Try the quit dialog on the phone once Result can throw a ball.
- Check the 10 scorecard cells stay readable on a narrow Android (they shrink below about 370 wide).
- Tune on the phone: lane size, cells, ball dot, weight text size, dialog dimming (`game_sizes.dart`).
- Save the last ball weight in preferences? Not for now, it always starts on Medium.
- Update the Throw setup screenshot: no dotted line or diamonds, frame numbers, Home chip, weight line, `Frame 1 : Ball 1`.
