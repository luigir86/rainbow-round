import 'package:material_ui/material_ui.dart';

import '../game/game_controller.dart';
import '../game/notes.dart';
import '../l10n/app_localizations.dart';
import '../widgets/hold_gear.dart';
import '../widgets/rainbow_circle.dart';
import '../widgets/sequence_staff.dart';
import '../widgets/xylophone.dart';
import 'settings.dart';
import 'settings_page.dart';

/// The one screen: the circle, the staff of the sequence under it, and the gear.
class RoundScreen extends StatelessWidget {
  const RoundScreen({super.key, required this.game, required this.settings});

  final GameController game;
  final AppSettings settings;

  /// The largest circle, on tablets: that of Low End.
  static const _largest = 420.0;

  /// Between the instrument and the staff.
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
            final staff = SequenceStaff(
              game: game,
              labels: labels,
              spokenLabels: spoken,
              // Under the instrument the staff leaves it most of the
              // height; beside the circle it has the whole of it.
              maxHeight: !xylophone && landscape
                  ? double.infinity
                  : MediaQuery.sizeOf(context).height *
                        (xylophone ? 0.18 : 0.42),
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
                  // The circle has the staff beside it when the phone lies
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
                                staff,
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
                              if (landscape) Expanded(child: staff) else staff,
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
