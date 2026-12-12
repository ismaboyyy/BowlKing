# Design

Candy-style look: bright colors, thick outlines, chunky buttons with a hard shadow underneath. Visual references are the images in this folder.

## Colors

| Token | Hex | Use |
|---|---|---|
| `teal700` | `#227C9D` | Sky top, info chips |
| `teal500` | `#17C3B2` | Primary button, selected option |
| `yellow` | `#FCFDAF` | Hero text, lane |
| `coral` | `#FE6D73` | Secondary button, card stripes, medium ball |
| `lilac` | `#EDC9FF` | Cards, hills |
| `ink` | `#164F66` | All text on light surfaces and all outlines |
| `cardFill` | `#F5E3FF` | Card background |
| `white` | `#FFFFFF` | Stripes, text on buttons |
| `black` | `#000000` | Splash screen only |

- Buttons and the sky use a simple top-to-bottom gradient: a lighter shade of the color at the top, the color at the bottom.
- Light and dark shades (button borders, shadows) are derived from these colors. Do not add new colors.
- White or yellow text on teal or coral is only allowed as large outlined text. Small text uses `ink` on `cardFill` or white.

## Ball

Each ball weight has its own shade of `coral` and its own size, so the player sees which ball was thrown. A heavier ball is darker and bigger.

| Weight | Token | Hex | Look |
|---|---|---|---|
| Light | `ballLight` | `#FE8A8F` | `coral` toward `white`, a bit smaller |
| Medium | `ballMedium` | `#FE6D73` | `coral` itself, normal size |
| Heavy | `ballHeavy` | `#C46670` | `coral` toward `ink`, a bit bigger |

- The ball weight chips on Throw setup use the same colors and sizes as the lane.

## Typography

Two fonts, bundled as assets:

- **Luckiest Guy**: titles, buttons, numbers.
- **Fredoka** (bold): body text and small labels.

| Style | Font | Size | Use |
|---|---|---|---|
| `scoreXL` | Luckiest Guy | 96 | Final score |
| `hero` | Luckiest Guy | 72 | Logo, STRIKE!/SPARE!/GUTTER!/MISS! |
| `title` | Luckiest Guy | 40 | Screen messages |
| `dialogTitle` | Luckiest Guy | 24 | Dialog titles |
| `button` | Luckiest Guy | 26 | Button labels |
| `heading` | Luckiest Guy | 20 | Card headings, chips |
| `body` | Fredoka | 20 | Instructions, tips |
| `caption` | Fredoka | 14 | Labels, frame numbers |

- Hero text: yellow fill, `ink` outline, shadow underneath.
- Button labels: white fill, thin outline in the button's border color.
- Both use one shared `OutlinedText` widget.
- Text scales with the system, up to a cap. Single-line text shrinks to fit so French never overflows.

## Shape

- Rounded corners everywhere.
- Hard shadow, no blur, under buttons, chips and cards. A pressed button moves down and its shadow shrinks.
- Big, chunky buttons. Every tap target is at least the platform minimum at the reference size.
- Even spacing, on a small grid.
- No screen scrolls, vertically or horizontally. A screen too short for its content scales down as a whole.
- The lane looks the same on Home, Throw setup and Result: same width, pins at their real size, running to the very bottom of the screen behind the bottom card. On Home it starts below the title.
- Throw setup keeps the lane visible during calibration and Swing, with a coral aiming arrow outlined in ink on the lane and the instructions below.
- A horizontal bar for the throw strength sits next to the frame and ball chip, running to the right margin, with the same round corners as the cards, a white border, its label centered above it and a gradient from teal on the left to coral on the right. It fills during Swing once the aim is locked, and Result shows its final value.

## Touch feedback

- Every tap on a button, chip, toggle or the EN and FR switch gives a light haptic tick, much lighter than the throw buzzes.
- Android uses a short vibration independent of the touch feedback setting; iOS keeps its native selection tick.
- When the ball hits the pins on Result, a short knock, shorter than a throw buzz so it never reads as one.

## Motion

- Splash: the screen stays black, then the logo pops in with the jingle and stays a little longer than it, then leaves the way it came (a small dip, a pop, then it shrinks, tilts, blurs and fades out). After a short black pause, the next page fades in.
- No motion sensor: the dashed rings spin and fade, then the coral stamp lands on the phone and stays. After that the screen keeps moving gently, so it never looks frozen:

| What | Starts | Motion |
|---|---|---|
| Stamp | when it lands | grows a little and back, in a loop |
| Phone | a moment after the stamp lands | sways side to side, in a loop |
| Glow | at once | brightens and grows, then dims and shrinks, in a loop |
| Title | after a short pause | a wave runs over the letters, left to right, each one growing a little, then a rest |
| Card stripes | at once | slide along the border, in a loop |

- Home: the logo pops in, then the screen keeps moving gently:

| What | Starts | Motion |
|---|---|---|
| Logo | when Home shows | pops in: grows past its size, then settles |
| Logo | after the pop | tilts slightly around its resting tilt, in a loop |
| Start game | at once | grows a little and back, in a loop, while enabled |
| Chip | when selected | pops a little bigger and back |
| Card stripes | at once | slide along the border, in a loop |

- Throw setup: the card stripes slide and THROW! pulses, as on Home. A selected chip pops.
- Swing: during calibration the lane arrow is hidden and the card title waves. The arrow then follows the phone and holds its direction after confirmation. Cancel does not pulse.
- Throw not detected: the title waves and the glow pulses, as on No motion sensor. The phone starts buzzing with the first wave.
- Result: the ball rolls up the lane, the pins it hits fall, then STRIKE!, SPARE!, GUTTER! or MISS! pops over the pins and fades out. Once it has popped, the bottom card with the button rises in. After a plain ball it rises at the same moment.

## Components

Built once and reused on every screen. They contain no business logic.

| Component | Description |
|---|---|
| `PrimaryButton` | Teal button. Main action on every screen. It pulses while enabled (`pulsing`), on by default. |
| `SecondaryButton` | Coral button. Only used for Home and Cancel. |
| `InfoChip` | Teal pill with white text (high score, frame and ball). |
| `OptionChip` | Selectable chip: teal when selected, white when not. |
| `CandyCard` | Lilac card with a coral and white striped border. The stripes slide (`moving`), on by default. |
| `ScorecardView` | Row of frame cells inside a `CandyCard`. |
| `HeroText` | Big outlined yellow text. |
| `WaveText` | Outlined title text with a wave running over its letters, left to right, after a short wait or at once (`delay`). Lines break between words. |
| `SkyBackground` | Sky gradient, hills and drifting clouds. |
| `GlowBackground` | Teal gradient with a light glow in the middle of the screen, no clouds or hills. Used for No motion sensor, Swing and Throw not detected. The glow can pulse (`pulsing`), off by default. |
| `LaneView` | Lane and pins, drawn in code. With bumpers on, it adds white bumpers along both gutters. |
| `LaneSlot` | Places the lane on a screen: centered, a bit wider than the screen, from where the screen says down to its bottom edge. Used by Home, Throw setup and Result. |
| `TopSlot` | Places a screen's top bar inside the page margins. Used by Home, Throw setup and Result. |
| `BottomSlot` | Places a screen's bottom controls inside the page margins, above the bottom safe area. Used by Home, Throw setup and Result. |
