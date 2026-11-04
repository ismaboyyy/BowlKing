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
| `hero` | Luckiest Guy | 72 | Logo, "Swing now!", STRIKE!/SPARE!/GUTTER! |
| `title` | Luckiest Guy | 40 | Screen messages |
| `button` | Luckiest Guy | 26 | Button labels |
| `heading` | Luckiest Guy | 20 | Card headings, chips |
| `body` | Fredoka | 16 | Instructions, tips |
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

## Touch feedback

- Every tap on a button, chip, toggle or the EN and FR switch gives a light haptic tick, much lighter than the throw buzzes.
- It follows the phone's touch vibration setting.

## Components

Built once and reused on every screen. They contain no business logic.

| Component | Description |
|---|---|
| `PrimaryButton` | Teal button. Main action on every screen. |
| `SecondaryButton` | Coral button. Only used for Home. |
| `InfoChip` | Teal pill with white text (high score, frame and ball). |
| `OptionChip` | Selectable chip: teal when selected, white when not. |
| `CandyCard` | Lilac card with a coral and white striped border. |
| `Scorecard` | Row of frame cells inside a `CandyCard`. |
| `HeroText` | Big outlined yellow text. |
| `SkyBackground` | Sky gradient, hills and drifting clouds. |
| `LaneView` | Lane, pins and ball, drawn in code. |
