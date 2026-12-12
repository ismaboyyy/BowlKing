# Contributing

To connect an Android phone over Wi-Fi, send the APK and open the app, follow [Run the app: Android](README.md#android).

Never push directly to `main`.

Never delete a branch, local or on GitHub, without a human approving it. Nothing deletes branches automatically.

## Workflow

1. Pull `main`.
2. Create a branch for one task, from the latest `main`. Never branch from another feature branch: once that one is squash-merged, yours still carries its old commits. If your task needs work that is not merged yet, wait for the merge.
3. Commit as you go. Messy commits are fine, they get squashed.
4. Pull `main` into your branch and fix any conflicts before you push.
5. Push and open a PR. Keep it a draft until it is ready.
6. Ask a teammate to review. Fix what they raise.
7. Once you have one approval and passing checks, click **Squash and merge** on the PR. Check that the title is a valid commit message.
8. Click **Delete branch**.
9. Clean up your machine:

```bash
git switch main
git pull
git branch -D <branch>
```

Use `-D`, not `-d`: a squash merge rewrites the commits, so git sees the branch as not merged.

To change a screen again after its merge, recreate its branch from the latest `main` with the same name (`git switch -c feat/home-screen origin/main`). Never reuse the old branch: its squashed commits would come back as conflicts.

Keep your clone in sync. Before you start work, run `git fetch --prune`, then `git branch -vv`. A branch marked `gone` was merged and deleted on GitHub: delete it locally with `git branch -D <branch>`. Branches you never pushed have no remote and are never marked `gone`.

Name branches `<prefix>/<short-name>`. Prefixes: `feat/`, `fix/`, `docs/`, `chore/`. Example: `feat/swing-screen`.

GitHub settings, set once by the repo admin (Settings > General):

- Allow only squash merging. Turn off merge commits and rebase merging.
- Keep **Automatically delete head branches** off.

## Example

```text
main          o------------s1--------------s2------->
               \         /   \           /
feat/swing     a1--a2--a3     \         /
fix/timeout                    b1--b2--b3
```

- `a1`, `a2`, `a3`, `b1`, `b2`, `b3`: your commits on a branch. Messy is fine.
- `s1`, `s2`: the one squash commit each branch becomes on `main`.
- `fix/timeout` starts after `s1`, so it begins from the latest `main`.
- Each branch is deleted after its merge. `main` keeps one commit per task.

## Commits and PR titles

The PR title becomes the commit on `main` (squash merge). Write it like a commit message:

```text
<gitmoji> <verb> <short summary>

- what changed, in a few words
- another change, or the reason behind it
```

- Start with the matching gitmoji, then a present-tense verb (`add`, `update`, `fix`, `remove`, etc.).
- Write in American English, all lowercase, no punctuation.
- Keep the title to one line. Put the bullets in the PR description.
- Stay high level. Never name files or folders.
- One task per commit.

Common gitmoji: ✨ feature, 🐛 fix, ♻️ refactor, ✅ tests, 📝 docs, 🔧 config. The full list is on [gitmoji.dev](https://gitmoji.dev).

## Pull requests

- Keep it small, one task each.
- Check the type of change in the PR template. Check several boxes when the PR really mixes types (for example a feature with its docs and tests).
- Say what changed and why. Add a screenshot for any UI change.
- Download the automatic calibration, aim, confirmed aim and result PNGs from the PR screenshots workflow run.
- Update the docs in the same PR when behavior, architecture or design changes.
- Split work by screen or layer to avoid conflicts. Warn the others before touching `pubspec.yaml`, `main.dart` or the ARB files.
- Ask the team before adding a dependency.

## Checks

Run every check (spelling, final newline, format, analysis, tests) with one script:

```bash
./scripts/check.sh
```

- Run it before you push. Merge only when it passes.
- The pre-commit hook runs the same script on every commit.
- If it blocks a commit: fix the problem, stage the files again, commit again.

Set up once, after cloning:

```bash
git config core.hooksPath .githooks
npm i -g cspell @cspell/dict-fr-fr
```

Without `cspell`, the spelling check is skipped.

## Imports

- Import the project's own files with package imports, never relative ones: `import 'package:game/domain/entities/throw_detection.dart';`, not `import '../entities/throw_detection.dart';`.
- The path then shows the layer (`domain/`, `data/`, `device/`, `app/`) and stays the same in `lib` and `test`.
- `flutter analyze` enforces it (`always_use_package_imports`), so `./scripts/check.sh` fails on a relative import.

## Language and spelling

- Write code, comments, docs, commit messages and English UI text in American English.
- Put French UI text in `*_fr.arb`, in Swiss French (for example `septante` and `nonante`).
- If `cspell` flags a valid word (a name, a technical term), add it to the `words` list in `cspell.json`.

## TODOs

- `TODO.md` at the root of the repo is the team's list of tasks and open points (things to check, decide or do). Each item is a checkbox. Tick it when it is done, never delete it, so the file keeps the history.
- Write a TODO as a comment starting with `TODO`, followed by a short reason.
- Run `./scripts/check.sh` to list every TODO in `lib` and `test`. It never blocks a commit.
- Remove every TODO before a feature is done, unless the team agreed to keep it.
