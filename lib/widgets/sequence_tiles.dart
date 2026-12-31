import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app/style.dart';
import '../app/theme.dart';
import '../game/game_controller.dart';
import '../game/notes.dart';
import '../l10n/app_localizations.dart';

/// The tiles under the circle: the sequence, written as it is heard, for the
/// child to read and repeat, on a second line when it is long. Only to look at: touching it does
/// nothing.
class SequenceTiles extends StatelessWidget {
  const SequenceTiles({
    super.key,
    required this.game,
    required this.labels,
    required this.spokenLabels,
    required this.longest,
    this.columns = 4,
  });

  final GameController game;
  final NoteLabels labels;
  final NoteLabels spokenLabels;

  /// The longest sequence of the game. Its lines have their room from the
  /// start, so that the circle does not move when a second one is needed.
  final int longest;

  /// How many tiles stand on a line.
  final int columns;

  /// The side of a tile, and of the place each one has, with room for the
  /// ring round the note to play now.
  static const tile = 60.0;
  static const place = 72.0;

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
          height: place * (longest / columns).ceil(),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topCenter,
            // A short sequence is centred; a long one goes on under its
            // first note, as words do.
            child: SizedBox(
              width: place * math.min(places, columns),
              child: Wrap(
                children: [
                  // Every note of the sequence has its place from the start,
                  // empty until it is heard, so that no tile ever moves.
                  for (var i = 0; i < places; i++)
                    SizedBox.square(
                      dimension: place,
                      child: i >= count
                          ? null
                          : missed && i == game.done
                          // The wrong note, in its place: its colour crossed
                          // out in red, until the sequence is heard again.
                          ? _Tile(
                              color: colors.notes[game.wrong!],
                              ink: colors.inks[game.wrong!],
                              disc: colors.disc,
                              name: null,
                              filled: false,
                              crossed: Theme.of(context).colorScheme.error,
                            )
                          : _Tile(
                              color: colors.notes[sequence[i]],
                              ink: colors.inks[sequence[i]],
                              disc: colors.disc,
                              name: labels.shownName(sequence[i]),
                              // While the child repeats, the tiles not yet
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
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.color,
    required this.ink,
    required this.disc,
    required this.name,
    required this.filled,
    this.now,
    this.crossed,
  });

  final Color color;

  /// The colour of the name when the tile is filled; on an empty one it is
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
    final style = Theme.of(context).textTheme.titleLarge!
        .copyWith(fontWeight: FontWeight.w700, color: filled ? ink : color);
    // No motion: a tile changes at once.
    return Container(
      margin: const EdgeInsets.all(1),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(
          RoundShape.fieldRadius +
              (SequenceTiles.place - SequenceTiles.tile) / 2,
        ),
        border: now == null ? null : Border.all(color: now!, width: 3),
      ),
      child: Container(
        width: SequenceTiles.tile,
        height: SequenceTiles.tile,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(RoundShape.fieldRadius),
          color: filled ? color : disc,
          border: Border.all(color: color, width: 4),
        ),
        child: crossed != null
            ? OverflowBox(
                maxWidth: SequenceTiles.place,
                maxHeight: SequenceTiles.place,
                child: Icon(
                  Icons.close_rounded,
                  color: crossed,
                  size: SequenceTiles.place,
                ),
              )
            : name == null
            ? null
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(name!, style: style),
                ),
              ),
      ),
    );
  }
}
