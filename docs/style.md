# Style sheet

What Rainbow Round looks like: Material 3 Expressive, dark, with one control. The structure is that of Low End's style sheet (`docs/style.md` there): sizes in `lib/app/style.dart`, colours in `lib/app/theme.dart` and `lib/app/palette.dart`, the shape of the circle in `CircleGeometry` (`lib/widgets/rainbow_circle.dart`). `test/style_test.dart` fails if a colour or a font size is written anywhere else; `test/theme_test.dart` and `test/accessibility_test.dart` check contrast, touch targets and labels.

## Colour

Always dark, flat fills, no gradients. Each colour means one thing:

| Meaning | Role |
| --- | --- |
| What can be touched: the middle with the ear | `RoundColors.pressFill`, the palette's `touch` |
| What is active: the ring round the note to play now, the star, the choice taken in a menu | `RoundColors.activeFill`, the palette's `active` |
| A note, and nothing else | `RoundColors.notes`; under a finger `played`; its name `inks` |
| What cannot be played now | grey (`asleep`) with its name (`asleepInk`, 4.5 : 1) |
| What is switched off in the settings | barely there (`off`), no name |
| A wrong note | a red cross (`ColorScheme.error`) over its colour |
| The ground and the disc | the palette's `ground`; blocks, borders and muted text are the ground mixed towards its `tint`, in Low End's amounts |

### Palette

Neutral, so that the only colours on the screen are the notes. Five colours in one place, `RoundPalette.anthracite` in `lib/app/palette.dart`; to change the look, change them there (and the launch screens: `colors.xml`, `web/`).

| Ground | Touch | Active | Tint | Text |
| --- | --- | --- | --- | --- |
| `#1F2022` | `#BDC2C9` | `#ECEDEF` | `#C4C8CE` | `#EFF0F2` |

### Notes

Pastels made as Material makes its tonal palettes, in HCT (hue, chroma, tone): `NoteColors` in `theme.dart`.

The colours schools use for the notes the world over (Boomwhackers), in pastels (Luigi, 1/1).

| | C red | D orange | E yellow | F green | G teal | A indigo | B violet |
| --- | --- | --- | --- | --- | --- | --- | --- |
| At rest | `#FFA399` | `#FFC698` | `#FFE88A` | `#A1D48A` | `#83EFE5` | `#A5B2FC` | `#E6C5FF` |
| Under a finger | `#E87367` | `#E89951` | `#DDC034` | `#69B24E` | `#00CBC1` | `#788CF4` | `#C897F1` |
| Name | `#59100D` | `#4C2700` | `#3A3000` | `#0B3900` | `#003734` | `#0F2274` | `#45196A` |

- **At rest**: nearly the same chroma for all (42, less where a light tone cannot hold it: orange, yellow, violet), so that none shouts over the others, and light tones (74 to 92).
- The tones are not all the same on purpose. With one tone, neighbours become one colour to eyes that do not see red or green: a deeper and a lighter note take turns instead.
- **Under a finger**: the same hue, a little fuller, about 14 tones deeper.
- **Name**: the same hue at tone 20 (18 on red and indigo), not black.

`theme_test.dart` checks the names (4.5 : 1), the ground (3 : 1), and that neighbours, and a note at rest and played, are told apart by normal and by colour-blind eyes.

## The circle

A ring from 0.54 to 0.98 of the radius, at most 420 dp wide. The slices are filled, without edges, with very round corners (26 dp outside, 14 towards the middle) and the same 8 dp between them all along. The middle is Material's cookie with seven sides, one for each note. The bars of the xylophone have round ends. **Nothing changes size or place**: a note lights up by its colour.

## The sequence

A staff in the treble clef (Luigi, 1/1: the half tiles did not work), engraved with MuseScore's Leland font (SMuFL, `assets/fonts/Leland.otf`), a space of 12 dp (`RoundShape.staffSpace`, down to 9 on a narrow phone). Always three lines of staff (Luigi, 1/1), the music shared among them so that the longest is as short as it can be; lines with no music yet show the staff and the clef. Lines, clef, stems, beams and bar lines in `onSurfaceVariant`; each head in the colour of its note, a half or a whole note with a line round that colour; the name under the staff in `titleSmall` bold, in the note's colour. Random notes are quarter notes with no time signature; a song has its own, its bar lines and a final double bar. Every note has its place from the start and the lines their room, so that nothing moves when the sequence grows. The note to play now is in a pale ring; a wrong one is crossed in red.

## Type

Google Sans Flex, the font of Material 3 Expressive, with its strokes and corners round (`ROND` 100); three weights, cut from the variable font for Latin letters. Every visible text in capitals. The names of the notes are `headlineSmall` (28), bold; on the xylophone they all shrink together when the widest does not fit. Settings: `bodyLarge` (16), group titles `titleSmall` (14), hints `bodySmall` (13), the smallest size there is.

## Settings

Groups of lines on raised blocks (`SectionGroup`), each line a name and a field that opens the menu (`MenuTile`, `showChoiceMenu`). A setting that has no effect in the mode chosen is not shown. With large text the field goes under its name.

## Icon

The circle of the app, small: the seven slices at rest round the light-grey cookie, on the ground (`tool/icon/icon.svg`). Android's adaptive icon has the ground behind and the drawing in front, inside the 66 dp every mask keeps, and a one-colour copy for themed icons. `python3 tool/icon/icon.py` draws it (the other ideas shown to Luigi are there too), `node tool/icon/render.js` makes the PNGs: the old Android sizes, the web, the Play Store.

## Motion

None in the game. The rest is Material's own (the page of the settings, its menus) and the ring that fills round the gear while it is held.
