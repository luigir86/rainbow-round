import 'package:material_ui/material_ui.dart';

import '../game/notes.dart';
import '../game/songs.dart';
import '../l10n/app_localizations.dart';
import '../widgets/menu_tile.dart';
import '../widgets/section_group.dart';
import 'settings.dart';

/// The grown-up's page, behind the gear held down, laid out as Low End's:
/// groups of lines, each with its menu. Every text in capitals, as
/// everywhere in the app.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    return Scaffold(
      appBar: AppBar(title: _Caps(l10n.settings)),
      body: ListenableBuilder(
        listenable: settings,
        builder: (context, _) => ListView(
          // The end scrolls clear of the navigation bar.
          padding:
              MediaQuery.paddingOf(context) +
              const EdgeInsets.only(top: 8, bottom: 16),
          children: [
            SectionGroup(
              title: l10n.game,
              children: [
                MenuTile<GameMode>(
                  title: l10n.gameMode,
                  selected: settings.mode,
                  choices: {
                    GameMode.sequence: l10n.gameSequence,
                    GameMode.free: l10n.gameFree,
                  },
                  onSelected: (v) => settings.mode = v,
                ),
                // Only the game of the sequences has sequences.
                if (settings.mode == GameMode.sequence) ...[
                  MenuTile<Song?>(
                    title: l10n.song,
                    hint: l10n.songHint,
                    selected: settings.song,
                    choices: {
                      null: l10n.songRandom,
                      for (final song in Song.values)
                        song: songTitle(l10n, song),
                    },
                    onSelected: (v) => settings.song = v,
                  ),
                  MenuTile<int>(
                    title: l10n.startLength,
                    selected: settings.startLength,
                    choices: {
                      for (final n in AppSettings.startChoices)
                        n: l10n.noteCount(n),
                    },
                    onSelected: (v) => settings.startLength = v,
                  ),
                  // A song has its own length.
                  if (settings.song == null)
                    MenuTile<int>(
                      title: l10n.longest,
                      hint: l10n.longestHint,
                      selected: settings.longest,
                      choices: {
                        for (final n in AppSettings.longestChoices)
                          n: l10n.noteCount(n),
                      },
                      onSelected: (v) => settings.longest = v,
                    ),
                ],
              ],
            ),
            SectionGroup(
              title: l10n.instrument,
              children: [
                MenuTile<Instrument>(
                  title: l10n.instrumentShape,
                  selected: settings.instrument,
                  choices: {
                    Instrument.circle: l10n.instrumentCircle,
                    Instrument.xylophone: l10n.instrumentXylophone,
                  },
                  onSelected: (v) => settings.instrument = v,
                ),
                MenuTile<NoteLabels>(
                  title: l10n.labels,
                  selected: settings.labelsFor(locale),
                  choices: {
                    NoteLabels.none: l10n.labelsNone,
                    NoteLabels.solfege: l10n.labelsSolfege,
                    NoteLabels.letters: l10n.labelsLetters,
                  },
                  onSelected: (v) => settings.labels = v,
                ),
                // A song needs every note.
                if (settings.song == null || settings.mode == GameMode.free)
                  MenuTile<int>(
                    title: l10n.activeSlices,
                    hint: l10n.activeSlicesHint,
                    selected: settings.activeCount,
                    choices: {
                      for (final n in AppSettings.activeChoices)
                        n: l10n.noteCount(n),
                    },
                    onSelected: (v) => settings.activeCount = v,
                  ),
              ],
            ),
            const SizedBox(height: 24),
            SectionGroup(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: _Caps(l10n.about),
                  onTap: () => _showAbout(context, l10n),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAbout(BuildContext context, AppLocalizations l10n) =>
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: _Caps(l10n.appTitle),
          content: _Caps(l10n.aboutText),
          scrollable: true,
          actions: [
            TextButton(
              onPressed: () => showLicensePage(
                context: context,
                applicationName: l10n.appTitle,
              ),
              child: _Caps(l10n.licences),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: _Caps(l10n.close),
            ),
          ],
        ),
      );
}

/// A text written in capitals and heard by a screen reader as it is.
class _Caps extends StatelessWidget {
  const _Caps(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text.toUpperCase(), semanticsLabel: text);
}

/// The title of [song] in the language of the app.
String songTitle(AppLocalizations l10n, Song song) => switch (song) {
  Song.alleMeineEntchen => l10n.songAlleMeineEntchen,
  Song.fraMartino => l10n.songFraMartino,
  Song.auClairDeLaLune => l10n.songAuClairDeLaLune,
  Song.rowYourBoat => l10n.songRowYourBoat,
  Song.jingleBells => l10n.songJingleBells,
  Song.maryHadALittleLamb => l10n.songMaryHadALittleLamb,
  Song.twinkle => l10n.songTwinkle,
  Song.oldMacDonald => l10n.songOldMacDonald,
  Song.happyBirthday => l10n.songHappyBirthday,
  Song.odeToJoy => l10n.songOdeToJoy,
};
