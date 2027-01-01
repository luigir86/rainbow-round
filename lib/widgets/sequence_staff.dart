import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app/style.dart';
import '../app/theme.dart';
import '../game/game_controller.dart';
import '../game/notes.dart';
import '../l10n/app_localizations.dart';

/// The sequence under the circle, written on a staff in the treble clef as
/// a score is engraved (MuseScore's Leland font): every note in its place
/// from the start, shown as it is heard, with the centre of its head in the
/// colour of its slice and its name under the staff. A song has its
/// rhythm, time signature and bar lines; random notes are quarter notes.
/// Only to look at: touching it does nothing.
class SequenceStaff extends StatelessWidget {
  const SequenceStaff({
    super.key,
    required this.game,
    required this.labels,
    required this.spokenLabels,
    this.maxHeight = double.infinity,
  });

  final GameController game;
  final NoteLabels labels;
  final NoteLabels spokenLabels;

  /// The most height the staff may take: smaller, it is drawn smaller.
  final double maxHeight;

  /// A staff space: the room between two lines.
  static const space = RoundShape.staffSpace;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final phase = game.phase;
    final count = switch (phase) {
      Phase.free || Phase.ready => 0,
      Phase.listen => game.shown,
      _ => game.sequence.length,
    };
    final spoken = [
      for (final n in game.sequence.take(count)) spokenLabels.nameOf(n),
    ].join(', ');
    return Semantics(
      label: count == 0 ? l10n.sequenceEmpty : l10n.sequence(spoken),
      excludeSemantics: true,
      child: IgnorePointer(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final layout = StaffLayout.forGame(
              game,
              maxWidth: constraints.maxWidth,
              names: labels != NoteLabels.none,
            );
            return Center(
              heightFactor: 1,
              child: SizedBox(
                width: math.min(layout.width, constraints.maxWidth),
                height: math.min(layout.height, maxHeight),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topCenter,
                  child: CustomPaint(
                    size: Size(layout.width, layout.height),
                    painter: _StaffPainter(
                      layout: layout,
                      game: game,
                      count: count,
                      labels: labels,
                      colors: RoundColors.of(context),
                      ink: Theme.of(context).colorScheme.onSurfaceVariant,
                      error: Theme.of(context).colorScheme.error,
                      nameStyle: Theme.of(context).textTheme.titleSmall!
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Where each note of a game stands on the staff, for every note the game
/// will have, so that nothing moves when a note is heard. Sizes in pixels.
class StaffLayout {
  StaffLayout({
    required this.lengths,
    required this.beats,
    required this.barsAfter,
    required this.meter,
    required this.finalBar,
    required double maxWidth,
    required this.names,
    this.space = SequenceStaff.space,
  }) {
    _lay(maxWidth);
  }

  /// The layout of the whole of [game]: its song, or its longest sequence
  /// of quarter notes, always on three lines (Luigi). On a narrow screen the
  /// staff is a little smaller, so that every line fits.
  factory StaffLayout.forGame(
    GameController game, {
    required double maxWidth,
    required bool names,
  }) {
    late StaffLayout layout;
    for (var space = SequenceStaff.space; space >= 9; space--) {
      layout = StaffLayout._forGame(
        game,
        maxWidth: maxWidth,
        names: names,
        space: space,
      );
      if (layout.width <= maxWidth) break;
    }
    return layout;
  }

  factory StaffLayout._forGame(
    GameController game, {
    required double maxWidth,
    required bool names,
    required double space,
  }) {
    final song = game.song;
    if (song == null) {
      final n = game.longestBeats;
      return StaffLayout(
        lengths: List.filled(n, 4),
        beats: List.filled(n, 1),
        barsAfter: const {},
        meter: null,
        finalBar: false,
        maxWidth: maxWidth,
        names: names,
        space: space,
      );
    }
    final bars = song.bars;
    final barsAfter = <int>{};
    var i = 0;
    for (final bar in bars.take(bars.length - 1)) {
      for (final beat in bar) {
        i += beat.length;
      }
      barsAfter.add(i - 1);
    }
    return StaffLayout(
      lengths: [for (final n in song.notes) n.length],
      beats: [for (final b in song.beats) b.length],
      barsAfter: barsAfter,
      meter: (song.beatsInBar, song.beatUnit),
      finalBar: true,
      maxWidth: maxWidth,
      names: names,
      space: space,
    );
  }

  /// Each note's length in sixteenths.
  final List<int> lengths;

  /// How many notes each beat has: two in one beat are drawn together.
  final List<int> beats;

  /// The notes a bar line follows.
  final Set<int> barsAfter;

  /// The time signature, or none.
  final (int, int)? meter;

  /// A double bar at the end.
  final bool finalBar;

  /// Room for the names under the staff.
  final bool names;

  final double space;

  /// How many lines of staff there are, always.
  static const lines = 3;

  /// The lines of music, from the top.
  final systems = <StaffSystem>[];

  /// The left of each note's head, and the line it is on.
  final noteX = <double>[];
  final noteSystem = <int>[];

  /// The second note of a beat with two, by its place: drawn beamed to the
  /// one before it when both are shorter than a quarter, else flagged.
  final pairSecond = <int>{};

  late double width;
  late double height;

  /// From the top of a line of music to its lowest staff line.
  double get bottomLine => 6.0 * space;
  double get systemHeight => (names ? 10.6 : 8.4) * space;

  static const _clef = 3.0;
  static const _meter = 2.2;
  static const _barGap = 1.3;

  /// The room a note takes, in spaces.
  double _slot(int i) {
    final length = lengths[i];
    var w = switch (length) {
      <= 1 => 2.2,
      2 => 2.5,
      3 => 2.5,
      4 => 2.7,
      6 => 3.3,
      8 => 3.8,
      12 => 4.4,
      _ => 5.0,
    };
    if (names) w = math.max(w, 2.6);
    if (_dotted(length)) w += 0.4;
    if (pairSecond.contains(i) && lengths[i - 1] >= 4) w += 0.7;
    return w;
  }

  static bool _dotted(int length) => length == 3 || length == 6 || length == 12;

  void _lay(double maxWidth) {
    var i = 0;
    for (final size in beats) {
      if (size == 2) pairSecond.add(i + 1);
      i += size;
    }
    // Groups that stay on one line: bars, or beats when there are none.
    final groups = <List<int>>[];
    var group = <int>[];
    i = 0;
    for (final size in beats) {
      for (var k = 0; k < size; k++) {
        group.add(i++);
      }
      if (barsAfter.contains(i - 1) || barsAfter.isEmpty) {
        groups.add(group);
        group = [];
      }
    }
    if (group.isNotEmpty) groups.add(group);

    double start(bool first) =>
        0.4 + _clef + (first && meter != null ? _meter : 0) + 0.4;
    double groupWidth(List<int> g) =>
        g.fold(0.0, (w, n) => w + _slot(n)) +
        (barsAfter.contains(g.last) ? _barGap : 0);

    // Three lines, with the groups shared so that the longest line is as
    // short as it can be.
    final n = groups.length;
    final k = math.min(StaffLayout.lines, n);
    double lineWidth(int from, int to) {
      var w = start(from == 0);
      for (var g = from; g < to; g++) {
        w += groupWidth(groups[g]);
      }
      return w;
    }

    var best = double.infinity;
    var cuts = <int>[];
    void search(int from, int left, List<int> chosen, double widest) {
      if (widest >= best) return;
      if (left == 1) {
        final w = math.max(widest, lineWidth(from, n));
        if (w < best) {
          best = w;
          cuts = [...chosen, n];
        }
        return;
      }
      for (var to = from + 1; to <= n - left + 1; to++) {
        search(to, left - 1, [
          ...chosen,
          to,
        ], math.max(widest, lineWidth(from, to)));
      }
    }

    search(0, k, [], 0);
    final lines = <List<List<int>>>[];
    var from = 0;
    for (final to in cuts) {
      lines.add(groups.sublist(from, to));
      from = to;
    }

    width = 0;
    for (var s = 0; s < lines.length; s++) {
      final system = StaffSystem(
        top: s * systemHeight,
        clefX: 0.4 * space,
        meterX: s == 0 && meter != null ? (0.4 + _clef) * space : null,
      );
      var at = start(s == 0);
      for (final g in lines[s]) {
        for (final n in g) {
          noteX.add(at * space + 0.5 * space);
          noteSystem.add(s);
          at += _slot(n);
        }
        if (barsAfter.contains(g.last)) {
          system.bars.add((at - 0.4) * space);
          at += _barGap - 0.4;
        }
      }
      final last = s == lines.length - 1;
      if (last && finalBar) {
        system.finalBar = (at - 0.2) * space;
        at += 0.6;
      }
      system.end = at * space;
      width = math.max(width, system.end);
      systems.add(system);
    }
    // Lines with no music yet still show the staff and its clef.
    while (systems.length < StaffLayout.lines) {
      systems.add(
        StaffSystem(top: systems.length * systemHeight, clefX: 0.4 * space),
      );
    }
    // Every staff as long as the longest, but the last of a song, which
    // ends at its double bar; random notes have a staff of a fair length.
    if (!finalBar) width = math.max(width, 24 * space);
    for (final system in systems) {
      if (system.finalBar == null) system.end = width;
    }
    height = systems.length * systemHeight;
  }

  /// The height of a staff position: 0 is the lowest line (E), the C under
  /// it is -2, the B on the middle line 4.
  double y(int system, int position) =>
      systems[system].top + bottomLine - position * space / 2;
}

/// A line of music.
class StaffSystem {
  StaffSystem({required this.top, required this.clefX, this.meterX});

  final double top;
  final double clefX;
  final double? meterX;
  final bars = <double>[];
  double? finalBar;
  late double end;
}

/// The position of [note] (0 the C) on the treble staff.
int staffPosition(int note) => note - 2;

class _StaffPainter extends CustomPainter {
  _StaffPainter({
    required this.layout,
    required this.game,
    required this.count,
    required this.labels,
    required this.colors,
    required this.ink,
    required this.error,
    required this.nameStyle,
  });

  final StaffLayout layout;
  final GameController game;
  final int count;
  final NoteLabels labels;
  final RoundColors colors;
  final Color ink;
  final Color error;
  final TextStyle nameStyle;

  double get sp => layout.space;

  // SMuFL code points.
  static const _gClef = '\uE050';
  static const _headBlack = '\uE0A4';
  static const _flag8Up = '\uE240';
  static const _flag8Down = '\uE241';
  static const _flag16Up = '\uE242';
  static const _flag16Down = '\uE243';

  /// The width of a black notehead, in spaces (Leland's metadata).
  static const _head = 1.3;
  static const _stem = 3.5;

  void _glyph(Canvas canvas, String glyph, Offset at, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: glyph,
        style: TextStyle(
          fontFamily: 'Leland',
          // A SMuFL font is a staff high.
          fontSize: sp * 4,
          color: color,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final base = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    tp.paint(canvas, at - Offset(0, base));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = ink
      ..strokeWidth = 0.11 * sp;
    for (var s = 0; s < layout.systems.length; s++) {
      final system = layout.systems[s];
      for (var p = 0; p <= 8; p += 2) {
        final y = layout.y(s, p);
        canvas.drawLine(Offset(0, y), Offset(system.end, y), line);
      }
      _glyph(canvas, _gClef, Offset(system.clefX, layout.y(s, 2)), ink);
      if (system.meterX case final x?) {
        final (top, bottom) = layout.meter!;
        _digits(canvas, top, x, layout.y(s, 6));
        _digits(canvas, bottom, x, layout.y(s, 2));
      }
      final bar = Paint()
        ..color = ink
        ..strokeWidth = 0.16 * sp;
      for (final x in [...system.bars, ?system.finalBar]) {
        canvas.drawLine(
          Offset(x, layout.y(s, 0)),
          Offset(x, layout.y(s, 8)),
          bar,
        );
      }
      if (system.finalBar case final x?) {
        canvas.drawRect(
          Rect.fromLTRB(
            x + 0.4 * sp,
            layout.y(s, 8),
            x + 0.9 * sp,
            layout.y(s, 0),
          ),
          Paint()..color = ink,
        );
      }
    }
    final sequence = game.sequence;
    final phase = game.phase;
    final missed = phase == Phase.oops || phase == Phase.again;
    for (var i = 0; i < math.min(count, layout.noteX.length); i++) {
      final wrong = missed && i == game.done;
      final note = wrong ? game.wrong! : sequence[i];
      // While the child repeats, the one to play now has a ring round it.
      _note(
        canvas,
        i,
        note,
        now: phase == Phase.yourTurn && i == game.done,
        crossed: wrong,
      );
    }
  }

  void _digits(Canvas canvas, int n, double x, double y) {
    final glyphs = String.fromCharCodes([
      for (final d in '$n'.codeUnits) 0xE080 + d - 48,
    ]);
    _glyph(canvas, glyphs, Offset(x, y), ink);
  }

  void _note(
    Canvas canvas,
    int i,
    int note, {
    required bool now,
    required bool crossed,
  }) {
    final s = layout.noteSystem[i];
    final x = layout.noteX[i];
    final position = staffPosition(note);
    final y = layout.y(s, position);
    final length = layout.lengths[i];
    final colour = colors.notes[note];
    final stemInk = ink;
    final stroke = Paint()
      ..color = stemInk
      ..strokeWidth = 0.1 * sp;

    // The ledger line of the low C.
    if (position <= -2) {
      final ly = layout.y(s, -2);
      canvas.drawLine(
        Offset(x - 0.4 * sp, ly),
        Offset(x + (_head + 0.4) * sp, ly),
        Paint()
          ..color = ink
          ..strokeWidth = 0.16 * sp,
      );
    }
    if (now) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x + _head / 2 * sp, y),
          width: 2.6 * sp,
          height: 2.2 * sp,
        ),
        Paint()
          ..color = colors.activeFill
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.28 * sp,
      );
    }

    // The head: all in the colour of its note. A half or a whole note,
    // open in a score, keeps its colour in the middle and has a line round
    // it instead.
    _glyph(canvas, _headBlack, Offset(x, y), colour);
    if (length >= 8) {
      canvas
        ..save()
        ..translate(x + _head / 2 * sp, y)
        ..rotate(-0.35)
        ..drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: 1.34 * sp,
            height: 0.92 * sp,
          ),
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.16 * sp,
        )
        ..restore();
    }
    if (length == 3 || length == 6 || length == 12) {
      final dotY = position.isEven ? layout.y(s, position + 1) : y;
      canvas.drawCircle(
        Offset(x + (_head + 0.55) * sp, dotY),
        0.22 * sp,
        Paint()..color = stemInk,
      );
    }

    // The stem, the flag or the beam.
    if (length < 16) {
      final pairFirst = layout.pairSecond.contains(i + 1);
      final pairSecond = layout.pairSecond.contains(i);
      final beamed =
          (pairFirst &&
              i + 1 < layout.lengths.length &&
              length < 4 &&
              layout.lengths[i + 1] < 4) ||
          (pairSecond && length < 4 && layout.lengths[i - 1] < 4);
      final up = position < 4;
      final stemX = up ? x + (_head - 0.05) * sp : x + 0.05 * sp;
      final tip = up ? y - _stem * sp : y + _stem * sp;
      canvas.drawLine(
        Offset(stemX, y + (up ? -0.17 : 0.17) * sp),
        Offset(stemX, tip),
        stroke,
      );
      if (beamed) {
        // Two short notes of one beat are joined by a beam at the height
        // of their stems, drawn with the first.
        if (pairFirst && count > i + 1) {
          final other = layout.noteX[i + 1] + (_head - 0.05) * sp;
          final beam = Paint()..color = stemInk;
          canvas.drawRect(
            Rect.fromLTRB(stemX, tip, other, tip + 0.5 * sp),
            beam,
          );
          final second = layout.lengths[i + 1];
          if (second <= 1) {
            canvas.drawRect(
              Rect.fromLTRB(
                other - 1.1 * sp,
                tip + 0.75 * sp,
                other,
                tip + 1.25 * sp,
              ),
              beam,
            );
          }
        } else if (pairFirst) {
          // Only the first of the two is heard yet: a flag of its own.
          _glyph(
            canvas,
            length <= 1 ? _flag16Up : _flag8Up,
            Offset(stemX - 0.05 * sp, tip),
            stemInk,
          );
        }
      } else if (length < 4) {
        _glyph(
          canvas,
          up
              ? (length <= 1 ? _flag16Up : _flag8Up)
              : (length <= 1 ? _flag16Down : _flag8Down),
          Offset(stemX - 0.05 * sp, tip),
          stemInk,
        );
      }
    }

    if (crossed) {
      final cross = Paint()
        ..color = error
        ..strokeWidth = 0.35 * sp
        ..strokeCap = StrokeCap.round;
      final c = Offset(x + _head / 2 * sp, y);
      const r = 1.1;
      canvas.drawLine(c + Offset(-r, -r) * sp, c + Offset(r, r) * sp, cross);
      canvas.drawLine(c + Offset(-r, r) * sp, c + Offset(r, -r) * sp, cross);
    }

    if (!crossed) {
      if (labels.shownName(note) case final name?) {
        final tp = TextPainter(
          text: TextSpan(
            text: name,
            style: nameStyle.copyWith(color: colour),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(x + _head / 2 * sp - tp.width / 2, layout.y(s, 0) + 2.4 * sp),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_StaffPainter old) => true;
}
