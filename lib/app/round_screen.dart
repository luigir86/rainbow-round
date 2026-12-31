import 'package:material_ui/material_ui.dart';

import '../game/game_controller.dart';
import '../game/notes.dart';
import '../l10n/app_localizations.dart';
import '../widgets/hold_gear.dart';
import '../widgets/rainbow_circle.dart';
import '../widgets/sequence_tiles.dart';
import '../widgets/xylophone.dart';
import 'settings.dart';
import 'settings_page.dart';

/// The one screen: the circle, the tiles of the sequence under it, and the gear.
class RoundScreen extends StatelessWidget {
  const RoundScreen({super.key, required this.game, required this.settings});

  final GameController game;
  final AppSettings settings;

  /// The largest circle, on tablets: that of Low End.
  static const _largest = 420.0;

  /// Between the instrument and the tiles.
  static const _gap = 24.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([game, settings]),
          builder: (context, _) {
            final locale = Localizations.localeOf(context);
            final labels = settings.labelsFor(locale);
            // A screen reader names the notes even with only the colours.
            final spoken = labels == NoteLabels.none
                ? (locale.languageCode == 'it'
                      ? NoteLabels.solfege
                      : NoteLabels.letters)
                : labels;
            final xylophone = settings.instrument == Instrument.xylophone;
            final instrument = xylophone
                ? Xylophone(game: game, labels: labels, spokenLabels: spoken)
                : RainbowCircle(
                    game: game,
                    labels: labels,
                    spokenLabels: spoken,
                  );
            final landscape =
                MediaQuery.sizeOf(context).width >
                MediaQuery.sizeOf(context).height;
            // Free play has no sequence, and leaves no room for one.
            final free = settings.mode == GameMode.free;
            final tiles = SequenceTiles(
              game: game,
              labels: labels,
              spokenLabels: spoken,
              longest: game.longestBeats,
              // Under a xylophone lying down there is room for one line only,
              // but a long one. A song longer than two lines of four has
              // lines of five, three at most.
              columns: xylophone && landscape
                  ? 8
                  : game.longestBeats > 8
                  ? 5
                  : 4,
            );
            // Seven bars side by side need nearly the whole width of a narrow
            // phone to be as wide as a finger.
            final side = xylophone && !landscape ? 8.0 : 16.0;
            return Stack(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    side,
                    landscape ? 16 : 56,
                    side,
                    16,
                  ),
                  // The circle has the tiles beside it when the phone lies
                  // down; the xylophone, as wide as the screen, always has
                  // them under it.
                  child: xylophone
                      ? Padding(
                          padding: EdgeInsets.only(top: landscape ? 40 : 0),
                          child: Column(
                            children: [
                              Expanded(child: instrument),
                              if (!free) ...[
                                SizedBox(height: landscape ? 8 : _gap),
                                tiles,
                              ],
                            ],
                          ),
                        )
                      : Flex(
                          direction: landscape
                              ? Axis.horizontal
                              : Axis.vertical,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: _largest,
                                  maxHeight: _largest,
                                ),
                                child: instrument,
                              ),
                            ),
                            if (!free) ...[
                              const SizedBox.square(dimension: _gap),
                              if (landscape) Expanded(child: tiles) else tiles,
                            ],
                          ],
                        ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: HoldGear(
                    label: l10n.settingsHold,
                    onOpen: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SettingsPage(settings: settings),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
