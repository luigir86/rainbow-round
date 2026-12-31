import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../game/game_controller.dart';
import '../game/notes.dart';
import 'dial.dart';
import 'instrument.dart';

/// Where the parts of the circle are: the ring and the middle of Low End's
/// dial ([DialGeometry]), as fractions of the radius.
abstract final class CircleGeometry {
  /// The hub in the middle, which shows the state and starts a game.
  static const hub = DialGeometry.hubFraction;

  /// The bronze of the hub stops a little before the slices.
  static const hubFill = 0.46;

  /// The corners of the slices, in dp: those of the metronome's beats.
  static const corner = 9.0;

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
                Center(
                  child: stateIcon(context, radius * CircleGeometry.hubFill),
                ),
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
    final dial = DialGeometry(size);
    final step = 2 * math.pi / count;
    for (var i = 0; i < count; i++) {
      final look = looks[i];
      // A wide edge stays inside the slice, so that it never grows.
      final inset = (look.edgeWidth - DialGeometry.edgeWidth) / 2;
      dial.paintSegment(
        canvas,
        startAngle: step * (i - 0.5) + DialGeometry.gap / 2,
        sweep: step - DialGeometry.gap,
        color: look.fill,
        corner: CircleGeometry.corner,
      );
      dial.paintSegment(
        canvas,
        startAngle:
            step * (i - 0.5) + DialGeometry.gap / 2 + inset / dial.ringOuter,
        sweep: step - DialGeometry.gap - 2 * inset / dial.ringOuter,
        inner: dial.ringInner + inset,
        outer: dial.ringOuter - inset,
        color: look.edge,
        stroke: look.edgeWidth,
        corner: CircleGeometry.corner,
      );
    }
    paintNoteNames(
      canvas,
      names: [for (var i = 0; i < count; i++) labels.shownName(i)],
      at: (i) => dial.ringPoint(step * i),
      room: dial.radius * 0.4,
      style: text,
      inks: [for (final look in looks) look.ink],
      scaler: textScaler,
    );
    canvas.drawCircle(
      dial.center,
      dial.radius * CircleGeometry.hubFill,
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
