# AdMoApp — Project Specifications

- **Module:** Advanced Mobile Applications (MA_AdMoApp)
- **Group:** Justin Gachet, Ismail Mehmeti, Jean-Nicolas Thurre
- **Technology:** Flutter (Android + iOS), Flutter Canvas (for animations), l10n (localization)
- **Date:** 03.10.2026

## Introduction

This document contains the specifications for our mini-project in the Advanced Mobile Applications module. The project is a mobile game inspired by the bowling mini-game in *Wii Sports*: the player physically mimics a bowling throw and the phone's gyroscope captures the motion to simulate the ball's release, throw strength and trajectory (like with the Wiimote).

## Objectives

- Deliver a playable single-player bowling game controlled by physical throwing gestures.
- Use the phone's gyroscope as the primary interaction sensor, giving the player immediate haptic feedback (vibration) on throw detection.
- Provide visual interfaces for :
  - configuring and starting a game
  - configuring your throws
  - See remaining pins
- Stretch goal : Add online multiplayer so several players can compete with their own phone in the same bowling game.

## Functional Description

### Session setup
On launch, the player configures a new bowling game. The player's goal is to beat their previous high score, which is displayed for reference. The player can configure:

- **Lane guides:** on/off — shows or hides the guiding lines on the lane to help aim the throw, and the bumpers that keep the ball out of the gutters.
- **Number of pins:** 1, 3, 7, or 10.
- **Number of frames:** 1 to 10 (standard bowling is played over 10 frames).

![Standard set of bowling pins](images/pins.jpeg)

*A standard set and positions of 10 bowling pins*

![Wireframe of the title screen](images/screen-title.png)

*Wireframe of the title screen.*

### Throw configuration
For each throw, the player can set the **Ball weight:** light, medium, or heavy. and see the the current state of the lane: how many pins remain and their position.
Before throwing, the player holds the phone still in a comfortable grip. An arrow on the lane shows live aim after calibration. The player confirms the direction before swinging, and Result shows the strength of the swing.

![Wireframe of the throw screen](images/screen-throw.png)

### Throw simulation
Once satisfied with the throw settings, the player taps a "Throw" button, then holds the phone and physically performs a throwing motion. The phone's gyroscope detects this motion and its speed:
- **One vibration** confirms the throw was registered, and the player can look back at the screen to see an animation of which pins fell.
- **Two vibrations** indicate the throw was *not* registered (no motion detected, throw performed backwards, etc.), and the player must retry.
- **One short vibration** on the result screen when the ball hits the pins, only if a pin falls.

![Wireframe of the throw result screen](images/screen-result.png)

*Wireframe of the result screen shown after a throw.*

### Game loop
Play continues following standard bowling rules (frames, strikes, spares) until the game ends. The player then sees their final score; if it beats their previous high score, the record is updated. The app then loops back to the initial screen for a new game.

## Stretch Objective

**Online multiplayer:** any player with a phone and an internet connection can join a shared bowling game. A "game master" creates a room (e.g. via a join code), and once players join, the session plays out like the classic single-player mode, with turns and scores tracked across all participants.

## Technical Constraints

| Constraint | Approach |
|---|---|
| Sensors | Gyroscope for throw detection, speed and relative heading; accelerometer for the initial vertical reference |
| Animations | Flutter Canvas for the throw and pin-fall animations |
| Localization | English + French interface |
| Feedback | Vibrations for throw confirmation/rejection |
| Error handling | Handling of undetected/invalid throws, network errors in multiplayer mode |
| Networking | Stretch goal : real-time room/session sync for multiplayer |

## Planning

| Date | Milestone |
|---|---|
| 14.09.2026 | Team formation, concept definition, gameplay research |
| 21.09.2026 | Draft specifications, define core gameplay loop |
| 28.09.2026 | Specifications submitted |
| 05.10.2026 | Specifications validated in class; adjust scope based on feedback |
| 12.10.2026 | Flutter project setup, familiarize with Flutter Canvas for animations |
| 19.10.2026 | Navigation skeleton |
| 26.10.2026 | Core gameplay logic: throw configuration UI, state handling, etc. |
| 02.11.2026 | Scoring rules (frames, strikes, spares) |
| 09.11.2026 | Gyroscope integration: throw detection, single/double vibration feedback |
| 16.11.2026 | Throw result animation, high-score persistence, full game loop |
| 23.11.2026 | UX polish, localization |
| 30.11.2026 | Error handling for edge cases, internal usability testing |
| 07.12.2026 | Stretch goal: online multiplayer |
| 14.12.2026 | Bug fixing |
| 21.12.2026 | Final polish before the break |
| 04.01.2027 | Report and prototype finalized and submitted (Monday); presentation and live demo |

*Documentation is done continuously throughout the project.*
