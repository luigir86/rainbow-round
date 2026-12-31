import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../game/game_controller.dart';
import '../game/notes.dart';
import 'instrument.dart';

/// Where the parts of the circle are, as fractions of its radius unless
/// said otherwise, and the shape of its slices.
abstract final class CircleGeometry {
  /// The ring of the slices.
  static const inner = 0.54;
  static const outer = 0.98;

  /// The hub in the middle, which shows the state and starts a game: where
  /// it is touched, and its fill, clear of the slices.
  static const hub = 0.52;
  static const hubFill = 0.45;

  /// The icon of the hub.
  static const icon = 0.42;

  /// The corners of a slice, away from the middle and towards it, and the
  /// gap between two slices: the same width all along, in dp. On a small
  /// circle the corners shrink with it.
  static const corner = 26.0;
  static const innerCorner = 14.0;
  static const gap = 8.0;

  /// The shape of the hub: Material's cookie with seven sides, one for each
  /// note.
  static final hubShape = MaterialShapeBorder(
    shape: MaterialShapes.cookie7Sided,
  );

  /// The outline of slice [note] of [count] in a circle of [size]: a piece
  /// of the ring whose four corners are arcs of a circle that touch both
  /// of its sides.
  static Path slice(int note, Size size, int count) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final rIn = radius * inner, rOut = radius * outer;
    final scale = math.min(1.0, radius / 170);
    final cOut = corner * scale, cIn = innerCorner * scale;
    final half = math.pi / count;
    final middle = angleOf(note, count);
    final a0 = middle - half, a1 = middle + half;
    // How far from the slice's side, seen from the centre, its corners turn.
    final dOut = math.asin((gap / 2 + cOut) / (rOut - cOut));
    final dIn = math.asin((gap / 2 + cIn) / (rIn + cIn));
    Rect ring(double r) => Rect.fromCircle(center: center, radius: r);
    Rect turn(double r, double angle, double corner) => Rect.fromCircle(
      center: center + Offset.fromDirection(angle, r),
      radius: corner,
    );
    const quarter = math.pi / 2;
    return Path()
      ..arcTo(ring(rOut), a0 + dOut, 2 * (half - dOut), true)
      ..arcTo(
        turn(rOut - cOut, a1 - dOut, cOut),
        a1 - dOut,
        quarter + dOut,
        false,
      )
      ..arcTo(
        turn(rIn + cIn, a1 - dIn, cIn),
        a1 + quarter,
        quarter - dIn,
        false,
      )
      ..arcTo(ring(rIn), a1 - dIn, -2 * (half - dIn), false)
      ..arcTo(
        turn(rIn + cIn, a0 + dIn, cIn),
        a0 + dIn + math.pi,
        quarter - dIn,
        false,
      )
      ..arcTo(
        turn(rOut - cOut, a0 + dOut, cOut),
        a0 - quarter,
        quarter + dOut,
        false,
      )
      ..close();
  }

  /// Where the name of a note is written: the middle of the ring.
  static const label = 0.76;

  /// The angle, in radians from three o'clock, of the middle of slice
  /// [note] of [count]: the low C at the top, then clockwise.
  static double angleOf(int note, int count) =>
      -math.pi / 2 + note * 2 * math.pi / count;

  /// What is under [point], in a circle of [count] slices and [size]: a
  /// slice, the hub (-1), or nothing (null).
  static int? hit(Offset point, Size size, int count) {
    final radius = size.shortestSide / 2;
    final v = point - size.center(Offset.zero);
    final d = v.distance / radius;
    if (d <= hub) return -1;
    if (d > 1) return null;
    // From the top, clockwise, half a slice back so the low C's slice
    // is centred on the top.
    final step = 2 * math.pi / count;
    var a = math.atan2(v.dy, v.dx) + math.pi / 2 + step / 2;
    a %= 2 * math.pi;
    return (a / step).floor() % count;
  }
}

/// The circle: seven slices from C to B round a hub that shows the
/// state, going up clockwise from the top.
/// Every finger counts at once, so several slices make a chord.
class RainbowCircle extends InstrumentView {
  const RainbowCircle({
    super.key,
    required super.game,
    required super.labels,
    required super.spokenLabels,
  });

  @override
  State<RainbowCircle> createState() => _RainbowCircleState();
}

class _RainbowCircleState extends InstrumentViewState<RainbowCircle> {
  @override
  int? hitAt(Offset point, Size size) =>
      CircleGeometry.hit(point, size, widget.game.noteCount);

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final colors = RoundColors.of(context);
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          final radius = size.shortestSide / 2;
          return touches(
            size,
            Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: CustomPaint(
                    painter: _CirclePainter(
                      looks: [
                        for (var i = 0; i < game.noteCount; i++)
                          noteLook(i, colors),
                      ],
                      middle: middleColor(context),
                      text: Theme.of(context).textTheme.headlineSmall!
                          .copyWith(fontWeight: FontWeight.w700),
                      textScaler: MediaQuery.textScalerOf(context),
                      game: game,
                      count: game.noteCount,
                      activeCount: game.activeCount,
                      labels: widget.labels,
                      spokenLabels: widget.spokenLabels,
                    ),
                  ),
                ),
                Center(child: stateIcon(context, radius * CircleGeometry.icon)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CirclePainter extends CustomPainter {
  _CirclePainter({
    required this.looks,
    required this.middle,
    required this.text,
    required this.textScaler,
    required this.game,
    required this.count,
    required this.activeCount,
    required this.labels,
    required this.spokenLabels,
  });

  /// How each slice is drawn now.
  final List<NoteLook> looks;

  /// The colour of the hub now.
  final Color middle;
  final TextStyle text;
  final TextScaler textScaler;
  final GameController game;
  final int count;
  final int activeCount;
  final NoteLabels labels;
  final NoteLabels spokenLabels;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    for (final (i, look) in looks.indexed) {
      canvas.drawPath(
        CircleGeometry.slice(i, size, count),
        Paint()..color = look.fill,
      );
    }
    paintNoteNames(
      canvas,
      names: [for (var i = 0; i < count; i++) labels.shownName(i)],
      at: (i) =>
          center +
          Offset.fromDirection(
            CircleGeometry.angleOf(i, count),
            radius * CircleGeometry.label,
          ),
      room: radius * 0.4,
      style: text,
      inks: [for (final look in looks) look.ink],
      scaler: textScaler,
    );
    canvas.drawPath(
      CircleGeometry.hubShape.getOuterPath(
        // Up a little: a shape with seven sides has its middle under that
        // of the box round it.
        Rect.fromCircle(
          center: center.translate(0, -radius * CircleGeometry.hubFill * 0.05),
          radius: radius * CircleGeometry.hubFill,
        ),
      ),
      Paint()..color = middle,
    );
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder => (size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    return [
      for (var i = 0; i < count; i++)
        if (game.isActive(i))
          CustomPainterSemantics(
            key: ValueKey('slice$i'),
            rect: Rect.fromCircle(
              center:
                  center +
                  Offset.fromDirection(
                    CircleGeometry.angleOf(i, count),
                    radius * CircleGeometry.label,
                  ),
              radius: radius * 0.18,
            ),
            properties: SemanticsProperties(
              label: spokenLabels.nameOf(i),
              textDirection: TextDirection.ltr,
              button: true,
              onTap: () {
                game.press(i);
                game.release(i);
              },
            ),
          ),
    ];
  };

  @override
  bool shouldRepaint(_CirclePainter old) => true;

  @override
  bool shouldRebuildSemantics(_CirclePainter old) =>
      old.spokenLabels != spokenLabels ||
      old.game != game ||
      old.count != count ||
      old.activeCount != activeCount;
}
