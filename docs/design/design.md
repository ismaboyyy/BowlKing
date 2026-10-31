# Design

Candy-style look: bright colors, thick outlines, chunky buttons with a hard shadow underneath. Visual references are the images in this folder.

## Colors

| Token | Hex | Use |
|---|---|---|
| `teal700` | `#227C9D` | Sky top, info chips |
| `teal500` | `#17C3B2` | Primary button, selected option |
| `yellow` | `#FCFDAF` | Hero text, lane |
| `coral` | `#FE6D73` | Secondary button, panel stripes, medium ball |
| `lilac` | `#EDC9FF` | Panels, hills |
| `ink` | `#164F66` | All text on light surfaces and all outlines |
| `panelFill` | `#F5E3FF` | Panel background |
| `white` | `#FFFFFF` | Stripes, text on buttons |
| `black` | `#000000` | Splash screen only |

- Buttons and the sky use a simple top-to-bottom gradient: a lighter shade of the color at the top, the color at the bottom.
- Light and dark shades (button borders, shadows) are derived from these colors. Do not add new colors.
- White or yellow text on teal or coral is only allowed as large outlined text. Small text uses `ink` on `panelFill` or white.

## Ball

Each ball weight has its own shade of `coral` and its own size, so the player sees which ball was thrown. A heavier ball is darker and bigger.

| Weight | Token | Hex | Derived from | Size |
|---|---|---|---|---|
| Light | `ballLight` | `#FE8A8F` | `coral`, 20% toward `white` | 0.88 × |
| Medium | `ballMedium` | `#FE6D73` | `coral` itself | 1 × |
| Heavy | `ballHeavy` | `#C46670` | `coral`, 25% toward `ink` | 1.12 × |

- The size multiplies the medium ball's size, which follows the lane's perspective.
- The same color and size are used wherever a ball is drawn, on the lane and in the chips.
- On Throw setup, the ball icon in each ball weight chip (Light, Medium, Heavy) must show that weight's color and size. The three icons keep the same proportions to each other as the balls on the lane.
- The ball's highlight, darker edge and `ink` finger holes are drawn the same way for every weight.

## Typography

Two fonts, bundled as assets:

- **Luckiest Guy**: titles, buttons, numbers.
- **Fredoka** (bold): body text and small labels.

| Style | Font | Size | Use |
|---|---|---|---|
| `scoreXL` | Luckiest Guy | 96 | Final score |
| `hero` | Luckiest Guy | 72 | Logo, "Swing now!", STRIKE!/SPARE!/GUTTER! |
| `title` | Luckiest Guy | 40 | Screen messages |
| `button` | Luckiest Guy | 26 | Button labels |
| `heading` | Luckiest Guy | 20 | Panel headings, chips |
| `body` | Fredoka | 20 | Instructions, tips |
| `caption` | Fredoka | 14 | Labels, frame numbers |

- Hero text: yellow fill, `ink` outline, shadow underneath.
- Button labels: white fill, thin outline in the button's border color.
- Both use one shared `OutlinedText` widget.
- Text scales with the system, capped at 1.2. Single-line text shrinks to fit so French never overflows.

## Shape

- Rounded corners everywhere: buttons 22, panels 24, chips 16.
- Hard shadow, no blur, under buttons, chips and panels. A pressed button moves down and its shadow shrinks.
- Button height 64, option chip height 44, minimum tap target 44×44.
- Spacing: multiples of 4, screen padding 16.

## Touch feedback

- Every tap on a button, chip, the lane guides toggle or the EN and FR switch gives a light haptic tick.
- The tick is much lighter than the throw vibrations (one buzz for detected, two for not detected), so the player never confuses them.
- The tick follows the phone's touch vibration setting. Off on the phone means off in the game.
- The shared components play the tick, so no screen adds it on its own.

## Motion

Values are drafts until tested on a phone.

- Splash: in 2,460 ms, the screen stays black for 500 ms, then the logo pops in, holds for 600 ms, then leaves the way it came (a small dip, a pop, then it shrinks, tilts, blurs and fades out). Then the next page fades in over 500 ms.
- No gyroscope: the dashed rings spin and fade, then the coral stamp lands on the phone and stays. After that the screen keeps moving gently, so it never looks frozen:

| What | Starts | Motion |
|---|---|---|
| Stamp | when it lands | grows to 1.06× and back, every 1,600 ms |
| Phone | 1,000 ms after the stamp lands | sways ±6°, every 3,200 ms |
| Glow | at once | brightens and grows, then dims and shrinks, every 4,000 ms |
| Title | after 2,500 ms | a wave runs over the letters, left to right, each growing to 1.15×, then a 900 ms rest |
| Panel stripes | at once | slide along the border, one stripe pair every 2,000 ms |

## Components

Built once and reused on every screen. They contain no business logic.

| Component | Description |
|---|---|
| `PrimaryButton` | Teal button. Main action on every screen. |
| `SecondaryButton` | Coral button. Only used for Home. |
| `InfoChip` | Teal pill with white text (high score, frame and ball). |
| `OptionChip` | Selectable chip: teal when selected, white when not. |
| `CandyPanel` | Lilac panel with a coral and white striped border. The stripes can slide (`moving`), off by default. |
| `Scorecard` | Row of frame cells inside a `CandyPanel`. |
| `HeroText` | Big outlined yellow text. |
| `WaveText` | Outlined title text with a wave running over its letters, left to right. Lines break between words. |
| `SkyBackground` | Sky gradient, hills and drifting clouds. |
| `GlowBackground` | Teal gradient with a light glow behind the title, no clouds or hills. Used for No gyroscope and Throw not detected. The glow can pulse (`pulsing`), off by default. |
| `LaneView` | Lane, pins and ball, drawn in code. |
