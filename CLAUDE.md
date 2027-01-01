# Rainbow Round (Flutter, Android)

A circle of seven notes (C to B), or a xylophone of the same seven bars chosen in the settings, for an autistic child: listen-and-repeat (the focus) and free play. Sister app of Low End (github.com/luigir86/Low-End): same structure, piano samples and conventions; shapes, colours and font are its own. Spec: the "Rainbow Round" design doc in the Claude project. What to work on, and what is taken from Low End and what is not: `docs/roadmap.md`. How it looks: `docs/style.md`.

## Commands

```
flutter pub get
flutter gen-l10n          # after editing lib/l10n/*.arb (generated Dart files are committed)
dart format lib test      # always before committing
flutter analyze
flutter test
flutter test test_screenshots --update-goldens   # look at the screens without a phone
```

## Product rules (keep them true)

- Luigi's three principles: the less the app moves or makes sound, the better; every action deliberate and every answer simple; never two ways to do the same thing.
- One screen: the instrument (circle or xylophone), the staff of the sequence (treble clef, heads in the notes' colours), the gear. Only the slices/bars are played; the staff never reacts to touch.
- The middle does one thing: it plays the sequence (to start, and after a mistake). In the colour of touch with an ear when it can be touched, dark and empty otherwise (the star at the end).
- Each colour means one thing: one is what can be touched (`pressFill`), one what is active (`activeFill`), a colour of the rainbow is always and only a note.
- The look is anthracite and light grey, neutral (`lib/app/palette.dart`), and the notes are the only colours, in pastels (`NoteColors.rainbow`): never full, loud colours, nor Low End's bronze and ebony (Luigi). One theme, no choice of it in the settings.
- The circle has its colours only when the child can play; otherwise its slices are grey and only the note that sounds shows its colour. Touches then make no sound and are not queued.
- The child's turn is the colours coming back, never a sound: any sound there is taken for a note.
- A mistake is silent: the wrong note crossed in red on the staff, grey circle, ~1 s lock, then the middle replays the same sequence. A round repeated right gets no reward; the only celebration (every slice lit + star, silent) is at the end of the game: eight notes at most for random notes (more is too many), the whole first phrase for a song (Luigi: longer is fine). A song keeps its own rhythm and grows a beat at a time; two notes in one beat come in together, beamed or flagged. Nothing moves by itself, and nothing changes size or place (every line of the staff has its room from the start). Notes sound only for the sequence and under the child's fingers. No timers, no score.
- Every visible text in capitals (note names, settings, dialogs): the child reads only capitals. Screen-reader labels stay in normal case.
- The settings open only with the gear held down.
- No "Simon" in names, texts or store keywords (Hasbro trademark), and not its look.

## Conventions

- The notes are HCT tonal colours of nearly one chroma (at rest, played, name: `NoteColors`), told apart by colour-blind eyes too (`theme_test.dart` measures it). Shapes are Material 3 Expressive's: very round, filled, no edges (Luigi: the first slices were "troppo spigolosi").
- Every user-visible text in both `.arb` files; colours from `lib/app/theme.dart`, sizes from `lib/app/style.dart`.
- Game timings live in `GameController`; UI motion uses `Durations.*` and is zero with fewer animations.
- Widgets come from `package:material_ui` (Material 3 Expressive), not `flutter/material.dart`; prefer Material's defaults. The workflows pin Flutter 3.50.4, as Low End.
- `lib/widgets/choice_menu.dart` and `section_group.dart` are copied from Low End: keep them alike, by hand.
- Sound goes through `NotePlayer`; tests use `SilentNotePlayer`.
