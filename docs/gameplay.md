# Gameplay

The game rules of BowlKing. The settings change how many pins stand and how many frames are played. With bumpers on, rails line both gutters, so the ball can't end in a gutter. Every other rule is standard bowling.

## Scoring

- A frame has up to 2 balls. All pins down with the first ball is a strike, and the frame ends. All pins down with the second ball is a spare.
- A strike scores its pins plus the pins of the next 2 balls. A spare scores its pins plus the pins of the next ball. Any other frame scores its pins.
- The last frame, whatever the frame count, works like the 10th frame of standard bowling. A strike or a spare there gives bonus balls, up to 3 balls in the frame. The pins are set up again after each strike or spare in that frame.
- With 1 pin, the same rules apply: a hit on the first ball is a strike, a miss then a hit is a spare.
- The highest score is 3 × pins × frames (300 for 10 pins and 10 frames).
- One high score is kept for all settings.

## Scorecard

- One cell per frame. The cells keep the size shown in the screenshots and the row is centered, whatever the frame count.
- Each cell shows the ball marks on top and the running total below. A cell not played yet shows its frame number.
- Marks: `X` for a strike, `/` for a spare, `-` for a ball with no pin down, otherwise the number of pins.
- A running total stays empty until the frame's score is final (a strike or a spare waits for its bonus balls).
- The current frame is highlighted. The last frame's cell has room for 3 marks.

## Throw

Draft rule, for the team to test on phones. The numbers are drafts.

- Hold the phone still in a comfortable grip; wait for the arrow to appear, aim and confirm, then swing back and forward with either hand.
- The arrow starts at the lane center. Its confirmed direction sets the straight trajectory. The ball does not curve.
- A clearly backwards swing is not a throw. Look at the phone while confirming the aim: that tells which way is forward.
- After a throw that is not detected, Try again starts over: calibration, aim and confirm.
- Power is the forward swing speed against the ball's full-power speed, capped at full. The power bar rises with the swing once the aim is locked, and Result shows its final value.
- A heavier ball knocks over pins along a wider path, but needs a harder swing for full power.
- The pins on the ball's path fall, and each can take down the pins right behind it. Its chance is the ball's chain chance times the power.
- The next ball is thrown at the pins still standing.
- With bumpers on, the ball rolls along the bumper instead of falling in the gutter. With them off, a ball past the lane edge is a gutter.

| Ball | Path reach (pin spacings) | Chain chance at full power | Full-power speed (rad/s) |
| --- | --- | --- | --- |
| Light | 0.5 | 0.4 | 6 |
| Medium | 0.6 | 0.55 | 9 |
| Heavy | 0.7 | 0.7 | 12 |

## Result screen

The button label depends on what comes next:

| Situation | Label |
| --- | --- |
| First ball of a frame, pins still standing | Next ball |
| The frame is over (strike, or second ball) | Next frame |
| A bonus ball follows in the last frame | Next ball |
| The game is over | Final score |

Hero text over the lane:

| Ball | Hero text |
| --- | --- |
| Strike | STRIKE! |
| Spare | SPARE! |
| No pin down, the ball fell in the gutter | GUTTER! |
| No pin down, the ball stayed on the lane | MISS! |
| Any other ball | None |

The info chip shows the frame and the ball (`Frame 7 : Ball 2`), with `Ball 3` for a bonus ball in the last frame.

## Pin layouts

Seen from the player, the far row on top. Every layout starts with the head pin (1) on the same spot and grows backward, so a smaller layout is the front of the next one. Pins keep the standard spacing.

10 pins, the standard triangle:

```text
7   8   9   10
  4   5   6
    2   3
      1
```

7 pins, the first three rows plus one pin centered behind pin 5:

```text
      7
  4   5   6
    2   3
      1
```

3 pins:

```text
  2   3
    1
```

1 pin:

```text
    1
```

## Sounds

All sound effects are `.mp3` files in `game/assets/sfx/`, named after the moment they play. They play over the music.

| Moment | File |
| --- | --- |
| Splash | `splash-jingle.mp3` |
| Throw detected, the ball leaves | `throw-release.mp3` |
| The ball rolls down the lane | `ball-roll.mp3` |
| The ball hits the pins | `pin-hit.mp3` |
| STRIKE! | `strike.mp3` |
| SPARE! | `spare.mp3` |
| GUTTER! or MISS! | `no-pins.mp3` |
| Throw not detected, with the two buzzes | `throw-not-detected.mp3` |
| No motion sensor | `no-motion-sensor.mp3` |
| Game over | `game-over.mp3` |
| New high score on Game over | `new-high-score.mp3` |
| Button tap, with the haptic tick | `button-tap.mp3` |
| Chip selected (pins, frames, ball weight, EN and FR) | `chip-select.mp3` |
| Swing starts | `swing-start.mp3` || Cancel on Swing | `swing-cancel.mp3` |

- On Result: release, roll until the ball reaches the pins, pin hit with a short knock vibration (none when no pin falls), then the hero text sound.
- The music (`game/assets/music/background.mp3`) loops under everything.
