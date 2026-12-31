# Style sheet

What Rainbow Round looks like. It is Low End's style sheet (`docs/style.md` there) with one control instead of many: sizes in `lib/app/style.dart`, colours in `lib/app/theme.dart`, the geometry of the circle in `lib/widgets/dial.dart`. `test/style_test.dart` fails if a colour or a font size is written anywhere else; `test/theme_test.dart` and `test/accessibility_test.dart` check contrast, touch targets and labels.

## Colour

Always dark, flat fills, no gradients. Each colour means one thing:

| Meaning | Role |
| --- | --- |
| What can be touched: the middle with the ear | `RoundColors.pressFill`, bronze `#D4A373` |
| What is active: the ring round the note to play now, the edge of the note under a finger, the star, the choice taken in a menu | `RoundColors.activeFill`, ivory `#EDDEC6` |
| A note, and nothing else | `RoundColors.notes` |
| What cannot be played now | only its edge (`edge`, 3 : 1) and its name (`asleepInk`, 4.5 : 1) |
| What is switched off in the settings | a faint edge (`edgeOff`), no name |
| A wrong note | a red cross (`ColorScheme.error`) over its colour |
| The ground and the disc | ebony `#18140F`; the greys are the ebony mixed towards sand, in Low End's amounts |

## The circle

Low End's dial: a ring from 0.55 to 0.97 of the radius, a middle of 0.52 (its fill stops at 0.46, clear of the ring), corners of 9 dp, at most 420 dp wide. **Nothing changes size or place**: a note lights up by its colour, and every dot of the sequence has its place from the start.

## Type

Edwin, regular and bold only. Every visible text in capitals. The names of the notes are `headlineSmall` (24), bold; on the xylophone they all shrink together when the widest does not fit. Settings: `bodyLarge` (16), group titles `titleSmall` (14), hints `bodySmall` (13), the smallest size there is.

## Settings

Groups of lines on raised blocks (`SectionGroup`), each line a name and a field that opens the menu (`MenuTile`, `showChoiceMenu`). A setting that has no effect in the mode chosen is not shown. With large text the field goes under its name.

## Motion

None in the game. The rest is Material's own (the page of the settings, its menus) and the ring that fills round the gear while it is held.
