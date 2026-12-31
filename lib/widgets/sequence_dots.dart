import 'package:material_ui/material_ui.dart';

import '../app/style.dart';
import '../app/theme.dart';
import '../game/game_controller.dart';
import '../game/notes.dart';
import '../l10n/app_localizations.dart';

/// The row of dots under the circle: the sequence, written as it is heard,
/// for the child to read and repeat. Only to look at: touching it does
/// nothing.
class SequenceDots extends StatelessWidget {
  const SequenceDots({
    super.key,
    required this.game,
    required this.labels,
    required this.spokenLabels,
  });

  final GameController game;
  final NoteLabels labels;
  final NoteLabels spokenLabels;

  /// The size of a dot, and of the place each one has, with room for the
  /// ring round the note to play now.
  static const dot = 38.0;
  static const place = 50.0;

  @override
  Widget build(BuildContext context) {
    final colors = RoundColors.of(context);
    final sequence = game.sequence;
    final phase = game.phase;
    final missed = phase == Phase.oops || phase == Phase.again;
    final repeating = phase == Phase.yourTurn || missed;
    final count = switch (phase) {
      Phase.free || Phase.ready => 0,
      Phase.listen => game.shown,
      _ => sequence.length,
    };
    final places = count == 0 && phase != Phase.listen ? 0 : sequence.length;
    final l10n = AppLocalizations.of(context);
    final spoken = [
      for (final n in sequence.take(count)) spokenLabels.nameOf(n),
    ].join(', ');
    return Semantics(
      label: count == 0 ? l10n.sequenceEmpty : l10n.sequence(spoken),
      excludeSemantics: true,
      child: IgnorePointer(
        child: SizedBox(
          height: RoundShape.rowHeight,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Every note of the sequence has its place from the start,
                // empty until it is heard, so that no dot ever moves.
                for (var i = 0; i < places; i++)
                  SizedBox.square(
                    dimension: place,
                    child: i >= count
                        ? null
                        : missed && i == game.done
                        // The wrong note, in its place: its colour crossed
                        // out in red, until the sequence is heard again.
                        ? _Dot(
                            color: colors.notes[game.wrong!],
                            ink: colors.inks[game.wrong!],
                            disc: colors.disc,
                            name: null,
                            filled: false,
                            crossed: Theme.of(context).colorScheme.error,
                          )
                        : _Dot(
                            color: colors.notes[sequence[i]],
                            ink: colors.inks[sequence[i]],
                            disc: colors.disc,
                            name: labels.shownName(sequence[i]),
                            // While the child repeats, the dots not yet
                            // played are rings, and fill as they are played;
                            // the one to play now is in a ring.
                            filled: !repeating || i < game.done,
                            now: phase == Phase.yourTurn && i == game.done
                                ? colors.activeFill
                                : null,
                          ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({
    required this.color,
    required this.ink,
    required this.disc,
    required this.name,
    required this.filled,
    this.now,
    this.crossed,
  });

  final Color color;

  /// The colour of the name when the dot is filled; on an empty one it is
  /// that of the note.
  final Color ink;
  final Color disc;
  final String? name;
  final bool filled;

  /// The colour of the ring round the note to play now, or null.
  final Color? now;

  /// The colour of the cross over a wrong note, or null.
  final Color? crossed;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium!
        .copyWith(fontWeight: FontWeight.w700, color: filled ? ink : color);
    // No motion: a dot changes at once.
    return Container(
      margin: const EdgeInsets.all(1),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: now == null ? null : Border.all(color: now!, width: 3),
      ),
      child: Container(
        width: SequenceDots.dot,
        height: SequenceDots.dot,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: filled ? color : disc,
          border: Border.all(color: color, width: 4),
        ),
        child: crossed != null
            ? OverflowBox(
                maxWidth: SequenceDots.place,
                maxHeight: SequenceDots.place,
                child: Icon(
                  Icons.close_rounded,
                  color: crossed,
                  size: SequenceDots.place,
                ),
              )
            : name == null
            ? null
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Text(name!, style: style),
                ),
              ),
      ),
    );
  }
}
