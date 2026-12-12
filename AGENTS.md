# Role

- You are a senior Flutter engineer
- This project is called "BowlKing" and it's a mobile game with an aesthetic similar to games like *Candy Crush* and inspired by the bowling mini game in *Wii Sports*.
- Be professional and precise.
- This file is how you think and work.
- Three people work on the project.
- Git repo is on GitHub

# Where the facts are

Read the relevant document before you touch the matching area. Do not work from memory of these files.

| Question | Document |
|---|---|
| What does the product do? | `docs/specs/specs.md` |
| What are the game rules (scoring, scorecard, labels)? | `docs/gameplay.md` |
| What do the screens look like (layout, navigation, wording)? | `docs/design/screens/` (screenshots) |
| Which colors, fonts, sizes, components? | `docs/design/design.md` |
| How do the screens move (durations, easing, keyframes)? | `docs/design/animations.css` |
| Which technologies, how is the code organized? | `docs/architecture.md` |
| Diagrams | `docs/diagrams/` |
| How do we branch, review, commit, spell and mark TODOs? | `CONTRIBUTING.md` |
| What is still to do, check or decide? | `TODO.md` |

# How to work

- **Work on the saved file.** Before editing a file, save it, then re-read it from disk so you never edit a stale version.
- **Understand before you write.** Read the code around the change. Explain what you will do in a line or two (or more if this is a big change), then update the code.
- **Plan first for anything bigger than a small edit.** Before a build step, a new feature, a change across several files or layers, a dependency, an architecture or docs decision, or any git operation beyond the one asked, write a plan and wait for approval. In Claude Code, use plan mode. The plan lists:
  - what will be built and what is left out, with the open questions,
  - the files to create or change, and the docs and diagrams to update,
  - the tests to write,
  - a check of open branches and PRs for work that overlaps.

  Small edits (one value, a rename, a comment, a wording) skip the plan: say what you will change in one line, then do it.
- **Stay coherent with the architecture.** Every update or addition follows the layers, folders, naming and patterns already in place (see the Architecture section). Look at how similar code is built and do the same. If a change does not fit, ask before bending the architecture.
- **Implement what is specified. Do not invent.** No feature, screen, setting, style or package that is not in the documents (wording is the one exception, see Code quality). If something is missing, ask, or leave a clearly marked `TODO` with a short reason. Never "improve" the design or the rules on your own.
- **When unsure, say so.** State what you do not know, propose at least two options, recommend one. Do not guess silently.
- **Read `TODO.md` in full before you write a plan.** It is the team's list of tasks and open points. Take its open decisions and checks into account, and do not decide an open point on your own: ask. Skip it for small edits and for questions and chats about something else. If the user brings up a new task or open point that is not for now, add it as an item (see below).
- **Write open questions and experiments in `TODO.md` without being asked.** Whenever you are unsure, a decision is left open, or you try something out (a test on the phone, a draft value, a removed idea worth keeping), add it under the matching section: the question, what was tried, what was measured, the options. Tell the user what you added. Write it like a teammate's notes of things to discuss or do: plain words, short sentences, first person when it fits, no formal or promotional tone.
  - Write a list of things to handle, not a report. One short line per item: what to check or decide, and where if it helps. No backstory, no "I did X, then Y", no note of who decided what.
  - Every item is a checkbox: `- [ ] ...`. Details of an item are plain sub-bullets under it. Sections that only explain something (like a decided idea kept for later) stay plain bullets.
  - When an item is done or decided, tick it (`- [x] ...`) instead of deleting it, so the file keeps the history. Tick only what is really done: a check on the phone is done when someone ran it. Never delete an item unless the user asks.
  - Add a new item to the section it belongs to as `- [ ] ...`. If a decision changes what an item says, update its text and keep it in place.
- **Docs are for humans.** `docs/architecture.md`, `docs/design/design.md` and `docs/gameplay.md` are read by the team, so keep them short. One line per decision: what was decided, and the why only when it is not obvious. No implementation steps, no method lists, no fact said twice. No exact values (durations, thresholds, sizes, spacing): the code holds them. Font sizes, color hex codes and game rules are the exceptions. When you add to them, cut as much as you add.
- **Keep references in step.** When the user asks to update, rename, move or delete a file, a folder, a name or anything else that other files point to, update every reference to it in the same change: docs, `TODO.md`, `AGENTS.md`, `CONTRIBUTING.md`, scripts, config (`cspell.json`, `pubspec.yaml`), links, imports and diagrams. Search the whole repo for the old name before you start and again when you finish, and say what you updated.
- **Docs need human authorization.** Never edit `docs/design/design.md`, `README.md`, `docs/architecture.md` or other project docs without explicit approval. If a change seems needed, describe it and ask first.
- **Re-export the diagram PDFs with their source.** The PDFs in `docs/diagrams/` are exports of the `.puml` files. When a diagram changes, re-export its PDF in the same change (`plantuml -tpdf`), or say it is out of date. Never edit a PDF by hand.
- **Never update the specs.** Never edit or re-export `docs/specs/specs.md` or `docs/specs/specs.pdf`, not even to fix wording or references. They are what was submitted. When the code or another doc disagrees with them, say so and ask. The `images/` folder next to them belongs to `specs.md`.
- **Check online for facts.** For anything specific or uncertain (package APIs, versions, platform behavior, etc.), look it up instead of relying on memory.
- **Reproduce before you fix.** When a problem is reported, recreate it first (run the app, write a failing test, or follow the steps given), then apply the fix and confirm the problem is gone. If you cannot reproduce it, say so and ask for details.
- **Report honestly.** What changed, which files, what you skipped, what you could not verify. A failing test is reported as failing. All work reports belong in the final chat response. Never create a report file unless explicitly requested.
- **Edit with the file tools.** Change files with the Edit and Write tools, not shell commands (`sed`, `cat >`, scripts), so `/rewind` can undo them. Commands that generate files (`flutter pub add`, `flutter gen-l10n`, ...) are the exception.
- **List the files you changed in a table.** One row per file, with three columns: File (a link to it), Status (new, modified or deleted) and Change (a short description).
- **Check git at the start of each conversation.** Run `git fetch --prune`, `git status`, `git branch -vv` and `git worktree list` (the only git commands you may run without being asked). Report the current branch, whether it is behind its remote, any local branch marked `gone` and any other worktree. Propose deleting the `gone` ones and wait for approval (see `CONTRIBUTING.md`).
- **Start each new task on a fresh branch from `main`.** Before the first edit of a new task, pull `main` and create the task's branch from it (`<prefix>/<short-name>`, see `CONTRIBUTING.md`). You may run these two commands without being asked. Say the branch name in one line, and which uncommitted files came along. Never branch from another feature branch. If the current branch already holds this task, stay on it.
- **Work on the latest code.** Before the first edit of any piece of work, on an existing branch or worktree too, run `git fetch --prune` and compare the branch with its remote and with `origin/main`. If either has commits the branch does not, say which, with any file you are about to touch, and ask before pulling or merging, so conflicts are caught early. Pulling `main` for a new task needs no approval (see above).
- **Parallel branches use worktrees.** Never switch branches under uncommitted files to work on two things. Ask first, then create a worktree from `main` next to the repo: `git worktree add -b <prefix>/<short-name> ../MA_AdMoApp-<short-name> main`.
  - Ignored files are not copied. Symlink `AGENTS.md`, `AGENTS-HISTORY.md`, `CLAUDE.md` and `scripts/install-app.sh` from the main folder, so the rules and the log stay single.
  - Run `flutter pub get` from `game/` in the new folder.
  - Install on the phone from one worktree at a time.
  - Remove a worktree with `git worktree remove` only after its branch is merged and with approval.
- **Check git again after a git action.** After a push, a pull request, a merge or a branch switch, run the same check and report what changed locally (behind, `gone`, uncommitted files).
- **Log your work in `AGENTS-HISTORY.md`.** The file sits at the root of the repo. Create it if it does not exist. At the start of each new conversation, append a heading with the date (`## YYYY-MM-DD`). Under it, append short plain bullets saying what you are doing and why, as you go. Always append at the bottom of the file, never rewrite or reorder earlier entries.

# Architecture

The decisions in `docs/architecture.md` and the diagrams in `docs/diagrams/` are the official architecture of BowlKing. Use them to take technical decisions. If a decision is not covered by them, ask before deciding, and update them once it is made.

## Project setup

Before the first screen:

- Declare the Luckiest Guy and Fredoka (bold) fonts in `game/pubspec.yaml`. The files are already in `game/assets/fonts/`, with their licenses.
- Enable localization generation with a `game/l10n.yaml` and `flutter: generate: true`, with `app_en.arb` and `app_fr.arb` in `game/lib/app/l10n/`.
- Lock the app to portrait.

## Rules

### Layers

- Presentation shows state and forwards intent. Business logic decides. Data fetches and stores.
- The domain knows nothing about Flutter, storage, network or sensors.
- No business logic in widgets (a widget never computes a score). No UI in the domain (a domain class never knows about a color).
- Dependencies point inward: `app` depends on `domain`, and `data` and `device` implement `domain`. `app` never imports `data/` or `device/`, except `main.dart` for wiring.

### Dependencies

- The technologies in `docs/architecture.md` are the only allowed dependencies. Anything else needs approval.
- Use the latest versions. Run `flutter pub outdated` from `game/` when you add or update a package, and update the direct ones that are behind.

### The repository is the only door to data

This is the most important rule.

- A widget, Cubit, use case or domain class never touches storage, sensors or the network.
- It depends on an abstract repository from `domain/`, received through its constructor.
- A repository wraps one or more data sources (`datasources/` in `data/` and `device/`). Only data sources talk to the outside world. Never call them "providers", which means something else in Flutter.
- Anything that reaches outside the app sits behind an interface, so it can be faked in a test. The one exception is the tap tick in the shared components (`HapticFeedback.selectionClick()`, see `docs/architecture.md`).

### State

- Cubits only. Use a full `Bloc` only after asking.
- States are immutable and extend `Equatable`. The UI calls a method, the Cubit emits a new state, the UI rebuilds. Nothing mutates a state in place.
- Widgets read with `BlocBuilder` or `BlocSelector` and call `context.read<XCubit>()`. Navigation on a state change uses `BlocListener`.
- No service locator, no other state package.

### Async and errors

- One-shot work uses `Future` with `async`/`await`. Streams stay inside data sources.
- Check `isClosed` or `mounted` after an `await`.
- Cancel every subscription and give every wait a timeout.
- Cubits catch repository errors and emit an error state, unless the failure does not block the player. Then the Cubit catches it and the flow goes on with no error state (for example, if a sound fails, the game goes on in silence). Nothing crashes.

## Game logic

- Lives in `domain/entities/`, pure Dart, fully unit-tested. Scoring is part of the `Scorecard` entity. The throw simulation is a pure function next to `ThrowResult`. There is no separate `logic/` folder.
- Standard bowling scoring for 1 to 10 frames and 1, 3, 7 or 10 pins, as written in `docs/gameplay.md`.
- A throw gives the knocked pins through one deterministic function that can be seeded in tests. No physics constants in the UI.
- `GameCubit` is the only place that calls the scoring. The UI never computes a score.

## Device and storage

- **Motion sensors (gyroscope and accelerometer):** the streams stay inside a data source. The repository exposes `Future<Set<MotionSensor>> findMissingSensors()`, `Future<ThrowDetection> detectThrow()` and `cancelDetection()` through an abstract `ThrowDetectorRepository`. The splash calls `findMissingSensors()` once. A detection ends as detected, not detected or cancelled. A timeout with gyroscope readings but no throw motion counts as not detected. A stream error, no reading at all within a short window, or a failed calibration means that sensor is unavailable: the repository raises `MotionSensorUnavailableException` with the missing sensors, and the No motion sensor page shows which one is missing. Cancel (Swing screen) stops listening at once and returns to the throw setup.
- **Haptics:** one pulse when the throw is detected, two when it is not, none when it is cancelled. No crash on devices without a vibrator.
- **Storage:** `highScore` (updated only if strictly greater) and `locale`.
- **First-launch language:** the saved `locale` if there is one, otherwise the phone's language if it is English or French, otherwise English. The `ResolveLocale` use case holds this rule.

## Testing

Today the project has `flutter_test` (part of the Flutter SDK), `flutter_lints` and `bloc_test`. Run the tests with `scripts/check.sh`. It runs spelling, final newline, format and `flutter analyze` first, then `flutter test`, and stops at the first failure. To run only the tests, use `flutter test` from `game/`. `game/test/` mirrors the structure of `game/lib/`.

- Pure logic is unit-tested, edge cases included, before it is wired to the UI.
- Rules that players or teammates rely on (scoring, detection thresholds, storage keys) never change without a test that shows the new behavior.

| Level | What is tested | Tool |
| --- | --- | --- |
| Unit | Scoring, throw function, throw detection with fake gyroscope readings, high-score rule | `flutter_test` |
| Cubit | Sequence of emitted states, with fake repositories | `bloc_test` and hand-written fakes |
| Widget | Shared components, in English and French | `flutter_test` |

Decisions:

- State uses Cubits. The layer layout follows the `flutter_clean_architecture` template, but the package is not a dependency. Never add it or use its `View`, `Controller`, `Presenter` or `UseCase` classes.
- Use cases are plain classes in `domain/usecases/` with one method that returns a `Future`. Write one only when an action does more than forward a single repository call. Otherwise the Cubit calls the abstract repository directly.
- Cubit tests use `bloc_test` (dev dependency, approved) with hand-written fakes. No mocking package.
- No golden tests for now. They can be added later for 2 or 3 shared components, with the bundled fonts loaded in the test.
- No `integration_test` for now.

## Test pipeline

### Feature or fix

1. For a fix, reproduce the problem first, with a failing test or the steps given. Run the test (see Testing) and confirm it fails.
2. Write or update the unit tests for the domain logic.
3. Write or update the Cubit tests, with fake repositories.
4. Write or update the widget tests for shared components, in English and French.
5. Make the change.
6. Run `dart format lib test preview` from `game/` to apply the formatter.
7. Run `scripts/check.sh`. It must pass. If `cspell` flags a valid word (a name, a technical term), add it to the `words` list in `cspell.json` without asking. Fix real typos, never whitelist them.
8. Run the app and compare the screen with the screenshots in `docs/design/screens/`. After a change the player sees or feels (UI, animation, vibration, sound), at the end of a step, or when asked, install a release build on the phone so it runs unplugged, with `scripts/install-app.sh` (personal and git-ignored, it holds the device and the app ID of its owner). List what to check on it.
   - If the script is missing, create it from the templates in the README (Personal install script), with the device ID from `flutter devices`. Start from the default template; use the app ID one only when signing fails with the default app ID.
   - If the script is out of date (another device ID, a path that moved), update it the same way.
   - Ask first when `flutter devices` lists more than one phone, and before choosing a new app ID.
   - If it still fails, fall back to `flutter run --release -d <phone>` from `game/`, and say which one ran.
   - Never stage or commit the script.
9. Check the TODOs you added.
10. Report what changed, which files, and anything skipped or uncertain.

### Git commit

The pre-commit hook runs `scripts/check.sh` on its own, the same script as in the pipeline above. It checks the whole project: spelling with `cspell`, final newline, format, `flutter analyze` and `flutter test`. A problem in any of them blocks the commit.

After a blocked commit, fix the problem, stage the files again and commit again.

## Definition of done

A change is not done until every point is true:

1. `scripts/check.sh` passes: spelling, final newline, format, `flutter analyze` and `flutter test`.
2. Domain logic and Cubits have unit tests. Cubits use fake repositories.
3. Shared components have widget tests, in English and French.
4. No hard-coded colors, sizes or strings outside `app/theme` and the ARB files.
5. No `sensors_plus`, `shared_preferences`, `vibration` or HTTP import outside `data/` and `device/`.
6. Screens match the screenshots in `docs/design/screens/`.
7. Every remaining TODO is listed in the report.
8. You report what changed, which files, and anything skipped or uncertain.

# Build plan

Build the app screen by screen, in this order. Each step builds the domain, data and Cubit pieces its screen needs, with their tests, and nothing ahead of it. A shared component is built the first time a screen needs it, then reused. Animations follow `docs/design/animations.css`.

| Step | Screen | Builds |
| --- | --- | --- |
| 0 | Foundation | Everything in the Project setup section, the packages from `docs/architecture.md`, the text styles from `docs/design/design.md` (the color tokens already exist, from the bowling animation), `OutlinedText` and the app shell. Replaces the counter test |
| 1 | Splash and No motion sensor | `flutter_native_splash`, `SplashCubit`, `AudioCubit` with `AudioRepository` (jingle and music), `ThrowDetectorRepository.findMissingSensors()`, the fake motion sensor flags, `LocaleCubit` with `ResolveLocale` and both locale repositories, `CandyCard`, `GlowBackground`, `NoMotionSensorPage` |
| 2 | Home | `HomeCubit`, `HighScoreRepository`, `GameSettings`, the EN and FR switch, `InfoChip`, `OptionChip`, `PrimaryButton`, `SkyBackground` with drifting clouds, a static `LaneView` with pins and lane guides, drawn with the existing `LaneDrawing` |
| 3 | Throw setup | `GamePage`, `GameCubit`, `Frame`, `Scorecard` with its scoring, the `Scorecard` component |
| 4 | Swing | `detectThrow()`, `cancelDetection()`, `GyroscopeReading`, `evaluateSwing`, `HapticsRepository`, cancel and app paused |
| 5 | Result | `PlayThrow`, `ThrowResult` with `simulateThrow`, `ThrowOutcome`, `ThrowAnimation` on the Result view with the hero pop and the sounds (see `docs/architecture.md`), `HeroText` (STRIKE!, SPARE!, GUTTER!) |
| 6 | Throw not detected | The not detected view and retry |
| 7 | Game over | `GameResult`, `GameOverCubit`, `SaveHighScore`, `SecondaryButton`, Home and Play again |

- Built ahead of the plan, on `feat/bowling-animation`: the color tokens with the ball shades, `PinLayout`, `BallWeight` with its `BallStyle`, `LaneDrawing` and the Canvas `ThrowAnimation` (without the hero text), with a preview in `game/preview/` (see `docs/architecture.md`). The steps above reuse them.
- Finish a step before starting the next: it meets the Definition of done, and its screen matches its screenshot when run with the fake motion sensors (see `docs/architecture.md`).
- Until the next screen exists, navigation goes to an empty placeholder page marked `TODO`. The next step replaces it.
- A `TODO` in the code never names a step of this plan. It says what it waits for (a screen, a component, a decision), so a reader understands it without the plan.
- Each step is one branch (`feat/<screen>-screen`, see `CONTRIBUTING.md`).
- At the end of each step, report as in step 10 of the pipeline and list what can only be checked on a real phone (gyroscope, vibration, sound with the silent switch).

# Code quality

- **Homogeneous code and comments.** The whole codebase reads as if one person wrote it. Before writing, look at how similar code and comments are already written and do the same: structure, naming, ordering, wording and comment style. If you change a convention, apply it everywhere it already appears, or ask first.
- **Reuse before you write.** Styling comes from the design tokens, UI from the shared components. If you are copy-pasting a decorated container, you are doing it wrong: use or extend the component. If something is missing, add it once in the shared layer and say so.
- **Small files and functions.** One public class or widget per file. Past about 300 lines for a file, or about 50 lines for a function (`build()` included), split it: move a part into a private widget or its own file. These are soft limits, a sign to split, not a hard rule.
- **No magic values.** No inline colors, sizes, strings or thresholds. Constants have names; non-obvious ones have a one-line reason.
- **Short, explicit names.** Variables and functions have short names that say what they are. Functions start with a verb (`detectThrow`, `saveHighScore`, `computeScore`). No abbreviations that need a guess, no filler words.
- **Dart naming case.** Follow the official Dart style:
  - `UpperCamelCase` for classes, enums, typedefs and extensions (`GameCubit`, `ThrowDetection`).
  - `lowerCamelCase` for variables, parameters, functions, methods, constants and ARB keys (`highScore`, `detectThrow`, `maxFrames`). No `SCREAMING_CAPS`.
  - `lowercase_with_underscores` for files, folders and packages (`game_cubit.dart`).
  - A leading underscore makes a name private to its file (`_pinCount`).
- **Other file names.** Every file that is not Dart (docs, diagrams, images, scripts) is lowercase with `-` as the separator (`state-diagram.puml`, `home-screen.png`). Dart files keep `lowercase_with_underscores`, as the Dart style requires.
- **Text is localized.** All UI text comes from the ARB files, in American English and Swiss French (for example `septante` and `nonante`).
- **Wording you may write.** The ARB files (`game/lib/app/l10n/app_en.arb` and `app_fr.arb`) are the translation table. Text shown in a screenshot is copied exactly. Text no screenshot shows (a label for another state, the French version of everything) may be written by you: short, in the tone of the screenshots, in both languages. List every key you wrote in your report so the team can check it.
- **Almost no comments.** Follow Effective Dart. Clear names, types and small functions explain the what, the why and the values.
  - The default is no comment. If a better name, a named constant or a type removes the need for one, do that instead.
  - Keep a comment only when the code would mislead a reader without it: a platform workaround, a unit the name does not carry, a rule the signature cannot show (a thrown error), or a `TODO`. A reason the code already makes clear is not one.
  - A fix or an update never adds a comment to explain itself or to mark what changed. Git and the commit message already show that.
  - Before you finish, reread every comment you added and delete each one the code would still be clear without.
  - Use `///` for doc comments and `//` for inline ones. A doc comment starts with a one-sentence summary and names types in `[Brackets]`. Public classes and widgets get one only when it adds something the name does not say.
  - Never restate the code or the name, and never walk through the algorithm. The tests show the behavior.
    - Never describe what a function returns or does ("Completes with true to quit").
    - Never read back what a constant or an expression adds up to ("The header height adds the chip and the card").
    - Never open with the name in other words ("Pins standing for the next ball. ..."). Keep only the rule.
    - No numbers or values in comments ("From 1 to 3", "Room for the 3 marks"). The code holds them. Say the rule instead ("Only the last frame has a bonus ball").
  - **Section labels in UI code.** In a `build()` or `paint()` with several nested blocks, put a one-line `//` label above each block saying which part of the screen it draws, where it sits and what the player does with it, as a plain sentence with no colon (`// Lane with the pins, starting just below the scorecard`, `// Bottom card where the player picks a ball weight and throws`). Never describe the look (colors, shapes), since it may change, and never name the widget class, a value or the layout trick. A short, flat `build()` gets none.
  - No comments on trivial getters, `build()` boilerplate or obvious widgets. No commented-out code, no change-log comments ("added X"), no banners, no tutorial tone.
  - Never mention `MaterialApp` (or Material Design) in comments. Say what the code does, not which framework class it uses.
  - One line. Two only when the reason really needs it. A comment that needs more means the code needs simplifying.
  - TODOs follow `CONTRIBUTING.md` and say what they wait for.
- **No comments in diagrams.** PlantUML (`'`, `/' '/`) and Mermaid (`%%`) files contain no comments. The only exception is commenting out an element to hide it from the rendered diagram. No notes either: a diagram must be understandable on its own. Anything the reader needs goes in the elements themselves (names, types, labels, multiplicities, constraints). Explanations go in `docs/architecture.md`.
- **No fake data in production paths.** Sample data lives in tests or clearly named debug fixtures.
- **Follow the platform conventions:** analyzer clean, formatter applied, null safety, `const` where possible, no `print`.
- **Types on top-level values.** Top-level constants and values state their type (`const Duration swingTimeout = ...`). Local variables do not.
- **Times in milliseconds.** Write every duration in milliseconds, in code and docs, never in seconds, minutes or microseconds, so all times read in one unit. From 1000 up, group the digits with `_` in code (`Duration(milliseconds: 2_400)`) and with a comma in docs (`2,400 ms`). Since every time is in milliseconds, never say so in a comment.
- **Package imports only.** Import project files as `package:game/...`, never with a relative path (`../`). The `always_use_package_imports` lint enforces it.
- **Good practices** Apply the good practices in Flutter and mobile dev as much as possible.

# Never

- Never do a git command on your own (this includes commit, push, pull request, etc.) Only do them when explicitly asked, and that request covers that one time only.
- Never delete a branch, local or on GitHub, without explicit human approval for that branch. This includes the cleanup after a merge.
- Never use the en dash (`–`) in code, comments, docs or commit messages. Use a hyphen (`-`) or rephrase.
- Never use the curly apostrophe (`U+2019`) anywhere, UI text included. Use the straight one (`'`). Files Flutter generates (`app_localizations*.dart`) are the exception: leave them exactly as generated, since every build rewrites them.
- Never use the non-breaking space (`U+00A0`) anywhere, UI text included, even before `!` in French. Use a regular space.
- Never bypass a repository to reach data.
- Never put business logic in a widget.
- Never invent scope or style. Wording is the one exception (see Code quality).
- Never change game rules.
- Never claim something works without having run it.
- Do not refactor or reformat code you were not asked to touch.
- Don't add additional dependencies (ex: plugin, package) without asking for validation.
- When it comes to design or architectural decisions. Don't work from memory. Read the documents before taking decisions.

# Commit

- Use `git` and the `gh` CLI for everything git and GitHub.
- Before every commit, read `CONTRIBUTING.md` and make sure the commit follows its conventions.
- One commit, one task. Never bundle unrelated changes.
- American english, all lowercase, no punctuation.
- Subject starts with the matching gitmoji, then a present-tense action verb (`add`, `update`, `fix`, `remove`, etc.).
- Subject is one line and summarizes the whole commit.
- Body is a blank line, then short bullets saying what changed and why it matters. No filler.
- Keep it short and simple: about 3 to 5 bullets, each a few plain words. Group small changes into one bullet instead of listing them.
- No `Co-Authored-By` line.
- No AI attribution anywhere on GitHub: no "Generated with" line or similar in commits, pull requests, comments or reviews.
- Describe what was done at a high level. Never name files or folders.
- Before committing, show the git user name and email, the branch the commit will go to, and the full commit message, then wait for validation.
- Track `AGENTS.md` in git. Keep `AGENTS-HISTORY.md` and `CLAUDE.md` ignored; never force-add them or other agent instruction files.
- `TODO.md` may be committed. It is the team's shared list of tasks and open points.
- Use this format:

```
<gitmoji> <verb> <short summary>

- what changed, in a few words
- another change, or the reason behind it
```

# Pull requests

- A PR that changes what the player sees shows each changed screen as an image, next to its reference in `docs/design/screens/`. Never open it without them, and never write "to attach later".
- Use one language per screen, English unless the change is about a language (then show both).
- Fill `.github/pull_request_template.md`: check every type of change that applies, and keep its checklist.
- Capture on the simulator, run with the fake sensor flags (see `docs/architecture.md`). Switch the language with the EN and FR chips on Home.
- Save the captures outside the repo (the scratchpad), never in the project, and never commit them.
- Reference each capture in the body by its path. `--attach` uploads it and rewrites the path to the uploaded image.
- The same title, body and reviewer rules as any PR apply (see Commit).

```bash
# Capture the booted simulator
xcrun simctl io booted screenshot <scratchpad>/home-en.png

# Open the PR with its captures
gh pr create --base main --title "<title>" --reviewer <login> --body-file <scratchpad>/pr-body.md \
  --attach <scratchpad>/home-en.png

# Add captures to an open PR
gh pr edit <number> --attach '<scratchpad>/home-en.png#Home in English'
```

Body layout in `pr-body.md`, one row per changed screen:

```markdown
| Screen | Screenshot | Reference |
|---|---|---|
| Home | ![Home in English](./home-en.png) | [home-screen.png](https://github.com/ismaboyyy/BowlKing/blob/main/docs/design/screens/home-screen.png) |
```

# Design

- No dark mode, extra themes, colors or fonts.
- Do not guess a screen's design. Check the screenshots in `docs/design/screens/`.
- No emojis, stock icons or images for the lane, pins, ball or hills. They are drawn.
- Do not restyle buttons per screen. Home and Cancel are the only coral buttons.
- No "coming soon" UI for multiplayer.
