#import "template.typ": *

#show: project.with(
  title: "BowlKing",
  course-name: "MA_AdMoApp",
  authors: (
    "Ismail Mehmeti",
    "Justin Gachet",
    "Jean-Nicolas Thurre",
  ),
  class: "MSE",
  years: "2026",
  version: "Version 1.0",
)

#set text(lang: "en")
#set smartquote(enabled: false)
#show link: set text(fill: blue)
#let claude-design = link("https://claude.com/product/design")[Claude Design]
#let figma-make = link("https://www.figma.com/make/")[Figma Make]

= Summary

BowlKing is a mobile bowling game inspired by the bowling mini-game in _Wii Sports_. The player swings the phone like a real throw. This project is part of the Advanced Mobile Applications module.

We built it with Flutter for Android and iOS. The gyroscope and the accelerometer detect the swing, and the game works out which pins fall. We also tested an agentic way of working: Claude Code and Codex wrote the code from the rules and design documents we prepared first, and we planned, reviewed and tested.

The game is playable in English and French, with more than 400 tests. The stretch goal, online multiplayer, is not done, and the throw detection values are still drafts.

TODO: results of the evaluation and the user tests.

= Introduction
This chapter details the idea of this project and our objectives.

== Context

This mini-project is part of the Advanced Mobile Applications module. The project is a mobile game inspired by the bowling mini-game in _Wii Sports_: the player physically mimics a bowling throw and the phone's gyroscope captures the motion to simulate the ball's release, throw strength and trajectory (like with the Wiimote).

== Objectives

The objectives set in the specifications:

- Deliver a playable single-player bowling game controlled by physical throwing gestures.
- Use the phone's gyroscope as the primary interaction sensor for throw detection.
- Provide visual interfaces for:
  - configuring and starting a game
  - configuring your throws
  - seeing the remaining pins
- Make the game available in French and English.
- Stretch goal: Add online multiplayer so several players can compete with their own phone in the same bowling game.

== Rules

@game-loop shows the flow of the game. Your goal is to knock down as many pins as you can and beat your high score.

*Your turn.* Each frame, you have up to 2 balls.

+ Pick a ball: light, medium or heavy.
+ Aim by turning your phone, then lock the aim.
+ Swing your arm back, then forward, like a real throw.

If the game doesn't register your throw, just try again.

*The balls.* The ball you pick changes how many pins it hits around your direction, how likely a chain reaction is (a fallen pin knocking over the pins behind it), and how hard you must swing to reach full power.

#table(
  columns: 4,
  [*Ball*],
  [*Hits pins around your direction*],
  [*Chain reaction (extra pins that fall)*],
  [*Swing strength for full power*],

  [Light], [Few], [Low], [Easy],
  [Medium], [More], [Medium], [Normal],
  [Heavy], [Most], [High], [Strong],
)

_Note: a soft swing still hits the pins around your direction, but makes a chain reaction less likely._

#let shot(name) = image("images/game-loop-" + name + ".png", height: 7.8cm)
#let shots(..names) = stack(dir: ltr, spacing: 6pt, ..names.pos().map(shot))

#figure(
  table(
    columns: (5.2cm, auto),
    stroke: 0.5pt + luma(180),
    inset: 5pt,
    align: (left + horizon, center + horizon),
    table.header([*Steps*], [*Screens*]),
    [
      #set text(size: 9pt)
      #set par(justify: false)
      *1. Home.* Set the bumpers, the number of pins and the number of frames, then start the game.

      *2. Throw setup.* Pick a light, medium or heavy ball and press Throw.
    ],
    shots("home", "throw-setup"),

    [
      #set text(size: 9pt)
      #set par(justify: false)
      *3. Aim.* Hold the phone still, turn it to aim the arrow, then lock the aim.

      *4. Swing.* Swing the arm back, then forward. If the throw is not detected, the player tries again.
    ],
    shots("aim", "swing"),

    [
      #set text(size: 9pt)
      #set par(justify: false)
      *5. Result.* The ball rolls, the pins fall and the score updates. This repeats until the last frame is played.

      *6. Game over.* The final score is shown, then the player goes back Home or plays again.
    ],
    shots("result", "game-over"),
  ),
  caption: [The game loop],
) <game-loop>

=== Notes

- *Bumpers:* when on, the ball never falls in the gutter. When off, aiming too far to the side is a gutter.
- *Scoring:* same as real bowling, for any number of pins and frames. The scorecard shows a strike as `X`, a spare as `/` and a ball with no pin down as `-`.
- *High score:* the game saves the highest score, no matter the number of pins and frames.

= Technical implementation

== Architecture

We split the code into three layers. Each layer has one job, and a layer only knows the layers inside it. This idea is called _Clean Architecture_.

- *Presentation* (`app/`): what the player sees. Each page has a widget, a Cubit and a state.
- *Domain* (`domain/`): the game itself, in pure Dart, with no Flutter, no sensor and no storage.
- *Data* (`data/` and `device/`): everything that talks to the outside world. `data/` saves the high score and the settings. `device/` handles the sensors, the vibrations, the sounds and the language of the phone.
- *`main.dart`*: the entry point of the app.

The domain is in the middle. The presentation depends on it, and the data layer implements the interfaces it defines. In other words, the game rules never know where a gyroscope reading or a high score comes from.

The most important rule of the project is that a repository is the only door to the data. A widget or a Cubit never reads a sensor or the storage itself. It receives an abstract repository, for example `ThrowDetectorRepository`, through its constructor. Only the data sources behind the repositories call the plugins.

This helps a lot with the sensors: we can replace them with fakes, in the tests and on the simulator. @architecture shows these layers for the game page.

#figure(
  image("images/game-architecture-sample.svg", width: 100%),
  caption: [Architecture of the game page (sample)],
) <architecture>

The full architecture and class diagrams are in the repository, in #link("https://github.com/ismaboyyy/BowlKing/tree/main/docs/diagrams")[`docs/diagrams/`]. They show every page and every class, so they are too big to read on a page of this report.

=== Domain

The domain is mostly entities: the scorecard and its frames, the throw detection, the aim and the throw simulation. Each one holds its own logic, so a rule like a strike bonus is tested without a phone.

The domain also has three use cases. A use case is a small class for an action that needs more than one repository call. When an action is a single repository call, the Cubit calls the repository directly.

- `PlayThrow` waits for the throw, vibrates once if it was detected and twice if not, then picks the pins that fall.
- `SaveHighScore` only saves the new score if it is strictly greater than the old one.
- `ResolveLocale` picks the language at the first launch.

@class-diagram shows the classes involved in a throw, from the use case to the pins.

#figure(
  image("images/throw-class-sample.svg", width: 13cm),
  caption: [Classes of a throw (sample)],
) <class-diagram>

== Technologies

We drew almost everything the player sees in Flutter, with `CustomPainter`: the lane, the pins, the ball, the animations, the sky with its clouds, and the icons like the aim arrow and the phone.

Below are the additional packages we used that aren't included in Flutter by default. We used the latest version of each one at the time we worked on the app.

#table(
  columns: (auto, 1fr),
  stroke: 0.5pt + luma(180),
  table.header([*Package*], [*What we use it for*]),
  [`flutter_bloc`, `equatable`], [State of each page, with Cubits and immutable states],
  [`sensors_plus`], [Gyroscope and accelerometer readings],
  [`vibration`], [Vibrations when a throw is detected or not],
  [`audioplayers`], [Sound effects and background music],
  [`shared_preferences`], [High score, language and bumpers choice],
  [`intl`], [English and French texts],
  [`flutter_native_splash`], [Launch screen shown by the phone before the game starts],
  [`bloc_test`], [Cubit tests],
  [`flutter_lints`], [Static analysis rules],
  [`flutter_launcher_icons`], [Generates the app icon from the game logo],
  [`cspell`], [Spelling check of the code and the docs],
)

== Gyroscope and accelerometer

The whole game is played with the motion sensors of the phone. It uses two of them, both read with `sensors_plus`:

#table(
  columns: (auto, 1fr, auto),
  stroke: 0.5pt + luma(180),
  table.header([*Sensor*], [*What it measures*], [*Used for*]),
  [Gyroscope],
  [How fast the phone turns around each of its three axes, in radians per second (rad/s). For example, 6.28 rad/s is one full turn per second.],
  [Aim, swing, strength],

  [Accelerometer],
  [The acceleration of the phone on its three axes. When the phone is still, it only measures gravity, so it shows where down is.],
  [Vertical reference],
)

The game asks each sensor for a reading 50 times per second. This is often enough not to miss the peak of a swing.

=== Why both sensors

A bowling swing is a rotation: the arm turns around the shoulder, and the phone turns with it. The gyroscope measures this rotation directly, so it is the sensor that detects the throw and gives its strength.

However, the gyroscope only gives rotations around the axes of the phone. It doesn't know where the floor is, or which way the player is facing. The same throw shows up on a different axis depending on how the phone is held: screen towards the leg, or screen facing up.

This is where the accelerometer comes in. Before each throw, the player holds the phone still, and the accelerometer gives the direction of gravity. With this vertical, the game can:

- measure the aim as a turn around the vertical, whatever the grip;
- know which way is forward, to reject a throw that goes backwards.

So the game needs both sensors. If one of them is missing, the game shows the No motion sensor page and names the missing one.

At first, we planned to use only the gyroscope, as written in our specifications. However, the gyroscope alone was too limited: without a vertical, we couldn't measure the aim the same way for every grip, or tell a forward throw from a backward one. So the accelerometer came in when we added the aim on the lane.

=== Calibration and aim

When the Swing screen opens, the player holds the phone still, in the grip they will throw with. For about 1.5 seconds, the game averages the accelerometer readings to find which way is down.

The player then turns the phone left or right, and an arrow on the lane follows. `ThrowAim` adds up the gyroscope readings to track how the phone has turned, and only keeps the turn around the vertical, like a compass heading. This heading is limited to 30 degrees on each side. Internally, the orientation is stored as a quaternion, which adds up 3D rotations correctly.

When the player presses Lock aim, the heading is frozen. At the same moment, the game saves which way is forward: the direction the screen faces, flattened on the floor.

=== Detecting the throw

Once the aim is locked, `ThrowDetection.evaluateSwing` looks at the gyroscope readings for two movements:

+ *Backswing:* the phone turns faster than 3 rad/s. Its average direction gives the axis of the throw.
+ *Forward swing:* on the same axis, but the other way, the phone turns faster than 5 rad/s and faster than during the backswing, within 1.2 seconds.

The axis comes from the backswing on purpose. A player may turn the wrist quickly as they let go of the ball, and this wrist turn could otherwise be taken for the throw. Since the axis isn't fixed in advance, either hand works too.

The game also uses the forward direction saved with the aim: if most of the swing goes backwards, it doesn't count. If no throw is found within 5 seconds, the throw is "not detected", the phone vibrates twice and the player tries again. A detected throw gives one vibration.

=== Strength, direction and pins falling

The speed of the throw is the peak of the forward swing, in rad/s. During the swing, the power bar at the top of the screen shows the peak so far. The speed then becomes a power from 0 to 1, divided by the speed needed for full power with this ball: 6 rad/s for the light ball, 9 for the medium one and 12 for the heavy one.

For example, a swing at 9 rad/s gives full power with the medium ball, but only 75% with the heavy one.

Generative AI helped us quite a bit to find these values and to tune the sensors. The values are still drafts, to confirm with more tests on different phones.

The locked aim gives the line of the ball.

`ThrowResult.simulateThrow` then picks the pins. Every pin close enough to the ball line falls, and a heavier ball reaches further. Each fallen pin can then knock down the pins just behind it. The chance of this chain reaction grows with the weight of the ball and with the power, so a soft swing makes fewer chain reactions.

== State management

The state is everything a screen needs to draw itself at a given moment: the score, the ball picked, the aim angle, and so on. We manage it with the `flutter_bloc` package, which offers two tools, the Bloc and the Cubit.

#table(
  columns: (auto, 1fr, 1fr),
  stroke: 0.5pt + luma(180),
  table.header([], [*Bloc*], [*Cubit*]),
  [The screen sends],
  [An event, for example a `WeightSelected` class],
  [A method call, for example `selectWeight(weight)`],

  [The state changes], [In a handler written for each kind of event], [Directly in the method, with `emit`],
  [Good for],
  [Tracing every event, or filtering a stream of events (for example waiting until the user stops typing)],
  [Simple actions, with less code],
)

We chose Cubits. None of our screens needs to trace or filter events, and a Cubit needs much less code for the same result. Both use the same widgets, so we could still turn a Cubit into a Bloc later if we needed to.

It works the same way on every screen. The widget calls a method on the Cubit, the Cubit emits a new state, and the widget rebuilds. A state is never changed in place: the Cubit always builds a new one with `copyWith`. For example, picking a ball:

```dart
void selectWeight(BallWeight weight) => emit(state.copyWith(weight: weight));
```

Each page has its own Cubit: `SplashCubit`, `HomeCubit`, `GameCubit` and `GameOverCubit`. Two Cubits are shared by the whole app: `LocaleCubit` for the language and `AudioCubit` for the sounds and the music.

The game itself is a single page, `GamePage`, and `GameCubit` decides which view it shows. @state-diagram shows its states.

#figure(
  image("images/game-state-sample.svg", width: 12cm),
  caption: [State diagram of the game page (sample)],
) <state-diagram>

== Storage

The game only saves three values on the phone. Three values don't need a database, so we used `shared_preferences`, a small key-value storage that works on Android and iOS.

#table(
  columns: (auto, auto, 1fr),
  stroke: 0.5pt + luma(180),
  table.header([*Key*], [*Type*], [*What it holds*]),
  [`highScore`], [Number], [The best score, one for all settings],
  [`locale`], [Text], [The language picked by the player, `en` or `fr`],
  [`bumpers`], [Yes / no], [Whether the bumpers were on in the last game],
)

_Note: the number of pins and frames is not saved. Both start at 10 at each launch._

== Animations

Most animations of the game are described in a CSS file in our design docs (`animations.css`). We then rebuilt each one in Flutter.
_Note: the animations were originally built in CSS because #claude-design uses web technologies (CSS, HTML, JavaScript) for its designs. We then extracted the animations and asked Claude to rebuild them in Flutter for our app._

=== No real physics

The game has no physics engine. When the animation starts with the ball rolling, pins falling, etc., the result is already known: `GameCubit` has the line of the ball and the list of pins that fall. The animation is only for visuals.

The pins that fall come from a simple rule in the domain, a bit like dominoes, in `ThrowResult`.

It works like this:

+ *The ball hits.* Every standing pin within reach of the ball line falls. The reach is counted in pin spacings: 0.5 for the light ball, 0.7 for the heavy one, so a heavy ball hits more pins on its way.
+ *The dominoes.* Each fallen pin goes into a queue. For each pin in the queue, the game looks at the pins in the next row, right behind it. Each one falls with a certain chance, and if it falls, it joins the queue and can knock the pins behind it in turn.
+ *The chance.* It is the chain chance of the ball times the power. For example, a heavy ball at full power knocks each pin behind with a 70% chance, and only 35% at half power.

For example, with the pins numbered as in real bowling (1 at the front, 7 to 10 at the back), a medium ball thrown straight down the middle hits pins 1, 2, 3, 5, 8 and 9 directly. Pins 4 and 6 can only fall by domino, from pins 2 and 3, with a 55% chance each at full power. The corner pins 7 and 10 then need pin 4 or 6 to fall first. This is how the same throw can give a strike once and leave the corner pins the next time.

The animation then shows this result in a way that looks believable.

This choice kept the game simple to test. The rules live in the domain, where tests can check them, and the animation can't change a score.

=== Preview

Tuning an animation by making a real throw every time would have been slow. `preview/throw_animation_preview.dart` plays sample throws outside the game, so we could adjust the timing without the sensors.

== Folder structure

The code follows the layers and folders of the #link("https://pub.dev/packages/flutter_clean_architecture")[`flutter_clean_architecture`] template. See the architecture diagram for more information on the overall architecture of the app.

```text
MA_AdMoApp/
├── docs/                           specs, rules, design, diagrams
├── scripts/                        check.sh: spelling, format, analyzer, tests
└── game/
    ├── assets/                     fonts, images, sound effects, music
    ├── test/                       mirrors lib/
    ├── preview/                    screen previews
    └── lib/
        ├── main.dart               wiring of the app
        ├── app/                    presentation: what the player sees
        │   ├── theme/              colors, text styles, sizes
        │   ├── l10n/               English and French texts
        │   ├── cubits/             app-wide cubits: language, audio
        │   ├── widgets/            shared components
        │   └── pages/              one folder per page: page, cubit, state
        ├── domain/                 game logic, pure Dart
        │   ├── entities/           scorecard, frames, throw simulation
        │   ├── usecases/           actions that combine repositories
        │   └── repositories/       abstract repositories
        ├── data/                   storage
        │   ├── repositories/
        │   └── datasources/
        └── device/                 sensors, vibration, audio
            ├── repositories/
            └── datasources/
```

== Languages

The game is in English and French. All the texts of the interface are in two ARB files, one per language (`app_en.arb` and `app_fr.arb`).

ARB files also handle plurals, so "1 pin" and "10 pins" come from the same text:

```json
"pinOption": "{count, plural, one{1 pin} other{{count} pins}}"
```

At the first launch, the game opens in the language of the phone if it is English or French, and in English otherwise.

== Collaboration

The code is on GitHub, and every change followed the workflow written in our `CONTRIBUTING.md`:

+ Create a branch from the latest `main`, for one task only (`feat/swing-screen`, `fix/backwards-throw`, ...).
+ Commit as often as needed. Before each commit, a Git hook runs `scripts/check.sh`: spelling, format, static analysis and all the tests. If one fails, the commit is blocked.
+ Open a pull request (PR) with the PR template, and ask a teammate for a review.
+ Merge with *squash and merge*, so each task is a single commit on `main`.

The commit messages follow the #link("https://gitmoji.dev")[gitmoji] convention: an emoji for the type of change, then a short sentence in lowercase. For example:

```text
✨ add swing, not detected and result screens (#15)
🐛 fix ios vibration (#13)
```

The number in parentheses is the number of the PR that GitHub adds when it squash-merges, so each commit on `main` links back to its PR.

Every PR follows a template with the same parts: what changed and why, the type of change, a screenshot next to its design reference for each changed screen, and a checklist (checks pass, new logic has tests, docs up to date, no new package without agreement).

= Tests

== Heuristic inspection

An inspection looks at the app with Nielsen's 10 heuristics, without users. The table below lists how each heuristic is met on the current screens.

#let heuristic-shot(name, width: 4cm) = image("images/heuristic-" + name + ".png", width: width)

#show table: set par(justify: false)

#table(
  columns: (3.2cm, 1fr, 5.4cm),
  stroke: 0.5pt + luma(180),
  inset: 5pt,
  align: (left + horizon, left + horizon, center + horizon),
  table.header([*Heuristic*], [*What the game does*], [*Screen*]),
  [Visibility of system status],
  [A chip always shows the frame and the ball (for example "Frame 7 : Ball 2"). The scorecard is visible on Throw setup, the high score on Home, and a power bar shows the strength of the swing.],
  [#heuristic-shot("visibility")],

  [Match with the real world],
  [The swing imitates a real bowling throw, and the scoring is the same as in real bowling.],
  [#heuristic-shot("real-world")],

  [User control and freedom],
  [Cancel during the swing goes back to Throw setup without counting a ball. Leaving the app during the swing does the same.],
  [#heuristic-shot("control")],

  [Consistency and standards],
  [The same buttons, chips, cards and lane appear on every screen. Only the Home button is coral, all other main actions are turquoise.],
  [#heuristic-shot("consistency")],

  [Error prevention],
  [The system back button is disabled during a game and on Game over. Leaving from Throw setup asks for a confirmation once a ball has been thrown. Aiming is a separate step, confirmed by a button before the swing.],
  [#heuristic-shot("prevention")],

  [Recognition rather than recall],
  [Each phase shows a short instruction, such as "Hold your phone still" or "Swing your arm back, then forward".],
  [#heuristic-shot("recognition")],

  [Flexibility and efficiency],
  [Home has default settings, and Play again keeps the same settings.],
  [#heuristic-shot("flexibility")],

  [Aesthetic and minimalist design],
  [Home only has three settings and Throw setup only one choice, the ball weight. Nothing is shown for multiplayer.],
  [#heuristic-shot("minimalist")],

  [Recover from errors],
  [Throw not detected gives tips for the next throw. A missing sensor gets its own page that names it. If a sound or a vibration fails, the game goes on without it.],
  [#heuristic-shot("recover-not-detected")],

  [Help and documentation],
  [There is no manual. The instruction shown on each phase takes its place.],
  [N/A],
)

TODO: confirm this table with at least two evaluators, then add the severity (0 to 4) and a fix for each problem found.

== SUS
todo

== UEQ
todo

= AI usage

This chapter explains how we worked with AI coding agents to make the game.

We used two agents:

#table(
  columns: (auto, auto, 1fr),
  stroke: 0.5pt + luma(180),
  table.header([*Agent*], [*Model*], [*Used by*]),
  [Claude Code], [Opus 5.5, Sonnet 5.5], [Justin],
  [Codex], [GPT-6.1 Sol, GPT-6.2 Sol], [Ismail and Jean-Nicolas],
)

== Write the structure first

Agents have a tendency to forget information over time and struggle to stay consistent between sessions. To avoid this as much as possible and to keep our codebase as homogeneous as possible, before the first line of game code, we wrote the documents below. They are the guidelines of the project, for the agents and for us.

#table(
  columns: (auto, 1fr),
  stroke: 0.5pt + luma(180),
  table.header([*File*], [*What it holds*]),
  [`docs/specs.md`], [The specifications of the project],
  [`docs/gameplay.md`], [The rules of the game],
  [`docs/design/`], [Colors, fonts and sizes, a mockup of every screen, and the animations in CSS],
  [`docs/architecture.md`, `docs/diagrams/`],
  [The technical decisions, with the architecture, class and state diagrams],

  [`CONTRIBUTING.md`], [How we branch, commit, review and spell],
  [`TODO.md`], [The tasks and the open questions],
  [`AGENTS.md`], [The instructions for the agents],
  [`AGENTS-HISTORY.md`], [The log of what the agents did, and why],
)

Most of the files above are plain markdown. Additionally, the diagrams are written in PlantUML (it takes text and turns it into a UML diagram) and we made the screen mockups with #claude-design. Having files in text format makes it easier for agents to read them.

=== AGENTS.md

`AGENTS.md` is a markdown file that the agent reads at the start of each session. In our case, we decided to indicate:

- *Where the facts are:* which document answers which question, to read before touching that part of the code.
- *How to work:* read the code before changing it, write a plan for anything bigger than a small edit and wait for approval, say when unsure and propose options.
- *The architecture rules:* the layers, the repository as the only door to the data, Cubits only, and no new package without asking.
- *The definition of done:* the checks pass, the logic has tests and the screen matches its design.
- *A build plan:* the order in which to build the screens, from the splash to Game over, one branch per screen.
- *A "Never" list:* for example, never run a git command without being asked, and never change the game rules.

Initially, the file was not in git. Each of us kept his own version, so we could tune it and try different rules.

=== TODO.md

`TODO.md` is a list of tasks and open questions, as checkboxes. The agents write in it too: when they are unsure, they add an item instead of deciding alone.

=== AGENTS-HISTORY.md

`AGENTS-HISTORY.md` is a log. At each session, the agent adds a short line for each thing it did, and why. This means a new session can keep track of what happened before. Each member of the group had his own file, this file isn't added to git.

== Checks

An agent can write hundreds of lines in a few minutes. Nobody can read all of them as carefully as code written by hand, so we made the project check itself as much as possible:

- *Tests.* The game logic is pure Dart, so the agent can test the scoring, the throw detection and the simulation without a phone. The project has more than 400 tests.
- *A check before each commit.* A Git hook runs the spelling, the format, the static analysis and the tests, and blocks the commit if one of them fails.
- *Fake sensors.* With a flag at launch, the app fakes the gyroscope and the accelerometer. The agent can then run the game on a simulator and look at every screen.
- *Pictures.* Each screen has a reference picture in our design docs, and a GitHub workflow captures the real screens on each PR, so we can compare the two.

== Claude vs Codex

One of our goals in our AI workflow is to have models behave as similarly as possible, whatever the model type. We did however notice some differences between Claude and Codex:

- *Tests:* Codex wrote about twice as many lines of tests for each line of game code.
- *Comments and docs:* Claude wrote more comments and much more documentation.
- *PR descriptions:* Codex was very precise about what was tested and what wasn't. For example, PR \#24 ends with: "Forward, sideways and backwards gestures still need physical trials."
- *Ideas:* Codex brought two good ones in PR \#18: the quaternion aim, and the workflow that captures the screens on each PR.
- *Cross-review:* on PR \#25, written with Claude, Ismail's review, done with Codex, found two edge cases in the rejection of backwards throws. Both were real bugs: we reproduced each one with a failing test, then fixed it. Having one agent review the other's work caught what the first one missed.

== Our philosophy

With this infrastructure in place, tasks went like this:

+ We describe the task to the agent.
+ For anything bigger than a small edit, the agent writes a plan: what it will build, which files change, which tests it will write, and its open questions. We answer the questions, then approve or correct the plan.
+ The agent creates a branch, writes the tests and the code, and runs the checks until they pass.
+ It installs the game on the phone, and lists what we should check by hand.
+ We try it. If something is wrong, we explain it, and the agent tries to fix it.
+ The agent shows us the commit message and the PR text. We approve them, and a teammate reviews the PR.

= Conclusion

All three of us come from the Haute école d'ingénierie et d'architecture de Fribourg, in computer science. One of our goals with this project was to test an agentic approach to developing an application. We believe that in the future, engineers will focus more (perhaps exclusively) on designing the architecture of systems and delegate coding entirely to AIs. With this project, we attempted to test this theory and we think it worked quite well. Our app is functional, and the collaboration went smoothly.

- *What was hard:* an agent can't test a physical gesture, so the throw detection needed many tries on real phones.
- *Our role:* it shifted to planning, answering the agent's questions, reviewing and testing by hand. This supports our theory, with one caveat: someone still has to judge if the game feels good.
- *Claude vs Codex:* both reached the same architecture and quality, which backs our goal of a workflow that doesn't depend on the model.
- *Design tools:* tools like #claude-design or #figma-make can now generate high-fidelity mockups, which speeds up development.
- *Risks:* depending on AI tools, shipping code we didn't write line by line, and needing the skill to review it.

== Possible improvements

- Add online multiplayer, so several players can compete with their own phone in the same game (the stretch goal from the specifications).
- Tune the throw detection: the thresholds and the swing speed to power values are still drafts.
- Add an online or local leaderboard. Currently only one high score is saved on the phone.
