# TODO

What's left to do, check or decide. Tick an item when it's done and keep it as one short line. Git has the details.

## Agent rules

- `AGENTS.md` contains the shared agent instructions and is tracked in git. `AGENTS-HISTORY.md` is the local log and stays ignored.
- At the end, we merge our remaining `AGENTS.md` versions into the shared file.

## Open

### Before v1

- [ ] Code quality
  - Merge PR 26, it brings the cleanup to main.
  - Add the missing `const` in `preview/game_over_preview.dart`.
  - Decide: storage calls have a timeout in the data source and again above it. Keep one?
  - After v1: `_findSwing`, `throwBall` and a few `build()` and paint methods are still long. `throw_animation.dart` and `no_motion_sensor_page.dart` are over 300 lines.
- [x] Comment quality
- [ ] User tests: people outside the team play it on their phones. Note what confuses them.
  - Does it feel fair? Do skill and luck balance? Then confirm the throw rule or change it.
  - Aim at side pins with both hands: does the ball follow the arrow?
  - Aim near the gutters, bumpers on and off.
  - Strength bar with each ball. Is the fill on Result too slow or too fast?
  - Android: normal, backwards and sideways swings with both hands, and bringing the arm back after a backwards one. Then tell the team about the rule.
  - Android: calibration readings arrive within 3,000 ms, or Swing says the accelerometer is missing.
- [x] Update README and contribution instructions with Android wireless debugging, APK installation and launch.
- [x] Add links to the main project folders near the top of README.
- [x] Document Android setup and confirm a debug build and Wi-Fi launch on the Fairphone 6.
- [x] Wave the Game over title too? No, it stays still.

## Notes

- Curve (no curve for now): a wrist twist at release would spin the ball, as in Wii bowling. The gyroscope gives the size of the twist but not a reliable direction for every grip, so it would need the accelerometer and an architecture change. The old measurement code is in this file's git history (`62264d2`).
- iPhone 12 swing values: backswing peak 4.5 to 5.5 rad/s, forward peak 6.3 to 11.4 rad/s, 540 to 800 ms apart. The throw axis depends on the grip (z with the screen facing the leg, x screen up).
- `flutter_native_splash:create` messes up `Info.plist` and `AndroidManifest.xml` (it drops portrait). Restore both after running it.

## Done

### Throw and detection

- [x] Catch only exceptions. The detector keeps `catch (_)` on purpose (an empty sensor stream throws a `StateError`).
- [x] `PlayThrow` reads detect, vibrate, simulate.
- [x] Visible calibration, 1,500 ms: good on the iPhone.
- [x] The aim stays locked through the swing.
- [x] Bumpers on: never a gutter. Off: a drift past the edge is a gutter.
- [x] Follow-through for power: not for v1, power stays the swing speed. Trace removed.
- [x] Full power at 6, 9 and 12 rad/s (light, medium, heavy). Values stay.
- [x] Balance tests check orderings only. Add a spare rate check if the second ball feels off.
- [x] French of the ball weight texts.
- [x] A throw: backswing of 3 rad/s, then a forward turn of 5 rad/s, within 1,200 ms.
- [x] Swing waits 5,000 ms before "not detected".
- [x] A silent gyroscope is missing after 3,000 ms at startup, 500 ms during Swing.
- [x] Speed is the peak forward turn rate.
- [x] Dropped, reopen if needed: two gestures needed, peak window tuning, brief spike rejection, replaying recorded throws.
- [x] Heading works with upright, tilted and screen-up grips.
- [x] Clearly backwards swings are rejected, sideways ones count. Both PR 25 review fixes work on the iPhone.

### Bowling animation

- [x] An impact burst replaces the reference's pin shadow and sparks.
- [x] Juice pass: dropped.
- [x] Knocked pins fade out by 92%, on purpose.
- [x] Lane proportions checked, and they stay in `lane_drawing.dart`.
- [x] One short knock when the ball hits the pins (`hitPins()`).

### Phone checks

- [x] Pin knock reads as an impact, not a second buzz.
- [x] MISS! looks and sounds like GUTTER!: fine.
- [x] Screenshots in `docs/design/screens/` stay as they are.
- [x] Fairphone startup showing No motion sensor once.
- [x] Android tap: short vibration, halved to match the iOS tick.
- [x] `ThrowOutcome` record pattern syntax.
- [x] A sensor dying silently is reported after `readingWindow`.
- [x] iOS motion permission.
- [x] Axes and units match on iPhone and Android.
- [ ] Run the user tests in `docs/evaluation.md` (tasks, SUS, UEQ) and fill in its Results section. Pick the participants and who observes.
- [ ] Full UEQ (26 items) or the short UEQ-S (8 items)? The full one is in the doc; UEQ-S is quicker after a game but has no per-scale detail.

### Project

- [x] Looked at the diagrams. Layout nits kept as they are.
- [x] Repo renamed to MA_AdMoApp.
- [x] One screenshot per changed screen in a PR.
- [x] PR template.
- [x] French pass over `app_fr.arb`.
- [x] `OutlinedText` sizes.
- [x] Architecture docs and diagrams match the code.
- [x] iPad locked to portrait. Only matters if we ship on iPad.

### Splash and No motion sensor

- [x] Audio: jingle, looping music, screen sounds.
- [x] Volumes: effects 0.4, music 1.
- [x] No motion sensor plays once and holds on the stamp, then idles (stamp pulse, phone sway, glow).
- [x] Title wave and moving card stripes.
- [x] Draft sizes, card shadow and glow position checked.
- [x] Fake detector: a swing ends after 1,000 ms at 9 rad/s.
- [x] Splash fades to the next page in 500 ms, logo exit plays the reveal backward.
- [x] `body` is 20, like `heading`.
- [x] Tilted titles: tried, removed.
- [x] Native launch screen stays black.
- [x] No vibration on No motion sensor.
- [x] Splash status bar.
- [x] No motion sensor scales down on small phones.

### Local Android setup

- [x] OneDrive read-only build folders: cleared.
- [x] Emulator crash on first capture: software rendering workaround.
- [x] Faster emulator: `-gpu host -feature -Vulkan` with `--no-enable-impeller` (deprecated, recheck after updates).
- [x] Kotlin cache failure on Windows: `-Pkotlin.incremental=false -Pkotlin.compiler.execution.strategy=in-process`.
- [x] `bowlking_pixel` emulator boots with `-no-snapshot -gpu software`.

### Home

- [x] Teal Start game button.
- [x] Frame choices wrap into two rows on narrow phones.
- [x] Branch and PR overlap checked before merging.
- [x] Lane pins scaled for Home.
- [x] Minimum height 700, shorter screens scale down.
- [x] Home motion is not too busy.
- [x] Lane top at 31%, front pins behind the card.
- [x] Lane is 4 pin spacings wide.
- [x] Lane guides became Bumpers (FR "Barrières"). The saved key changed, so it resets to on once.

### Throw setup

- [x] Grip text on a small phone.
- [x] French texts.
- [x] Quit dialog.
- [x] Scorecard readable on narrow Android.
- [x] Sizes tuned on the phone.
- [x] Ball weight always starts on Medium.
- [x] Screenshot stays as it is.

### Swing

- [x] French texts.
- [x] Calibration, aiming and fast rotations.
- [x] Arrow and power bar on both phones.
- [x] One buzz detected, two not detected, lost gyroscope shows No motion sensor.
- [x] iOS buzz error fixed.
- [x] Final score placeholder replaced by Game over.

### Result

- [x] French texts. STRIKE and SPARE stay in English.
- [x] Hero text place and size.
- [x] Screenshot stays as it is.

### Throw not detected

- [x] French texts.
- [x] Tips and missing motion lines differ from the screenshot on purpose.
- [x] Draft sizes.
- [x] No Home button: the only way out is to throw again.
