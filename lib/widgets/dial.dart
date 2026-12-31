import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The geometry of Low End's dial, copied from its `lib/widgets/dial.dart`
/// (31 December 2026): the same ring, the same middle and the same soft
/// corners, so that the two apps look like one family. Keep it the same.
class DialGeometry {
  DialGeometry(Size size)
    : center = size.center(Offset.zero),
      radius = size.shortestSide / 2;

  final Offset center;

  /// Radius of the whole dial, its background disc.
  final double radius;

  /// The ring where each section draws its segments, between [ringInner]
  /// and [ringOuter].
  double get ringOuter => radius * 0.97;
  double get ringInner => radius * 0.55;

  /// The hub as a fraction of the dial: its diameter over the dial's.
  static const hubFraction = 0.52;

  /// The plain centre, where the note or the tempo goes.
  double get hub => radius * hubFraction;

  /// The gap left between neighbouring segments, in radians.
  static const gap = 0.06;

  /// Paints the background disc and the hub.
  void paintBase(Canvas canvas, {required Color disc, required Color hub}) {
    canvas.drawCircle(center, radius, Paint()..color = disc);
    canvas.drawCircle(center, this.hub, Paint()..color = hub);
  }

  /// Width of the edge drawn round every segment, see [paintSegment].
  static const edgeWidth = 1.5;

  /// Paints one ring segment from [startAngle] (0 is the top, clockwise)
  /// across [sweep] radians, between radii [inner] and [outer] (the whole
  /// ring by default). With a [border], an edge of that colour goes round
  /// it. The dials give every segment the same edge, lit or off (the
  /// theme's outline, at least 3:1 on the disc): a segment that is off
  /// keeps a soft fill, so that the lit ones stand out by their colour, and
  /// the edge keeps the shape of each one visible. [corner] is the radius of
  /// the outer corners in dp, where the dial's own ([cornerMax]) would look
  /// too sharp or too round for the size of its segments.
  void paintSegment(
    Canvas canvas, {
    required double startAngle,
    required double sweep,
    required Color color,
    double? inner,
    double? outer,
    double? stroke,
    Color? border,
    double? corner,
  }) {
    final rIn = inner ?? ringInner, rOut = outer ?? ringOuter;
    final start = startAngle - math.pi / 2;
    final Path path;
    if (sweep >= 2 * math.pi - 1e-6) {
      // A whole ring, with no gap (a bar of one beat): two circles.
      path = Path()
        ..fillType = PathFillType.evenOdd
        ..addOval(Rect.fromCircle(center: center, radius: rOut))
        ..addOval(Rect.fromCircle(center: center, radius: rIn));
    } else {
      path = roundedSegment(start, sweep, rIn, rOut, corner: corner);
    }
    final paint = Paint()..color = color;
    // With a [stroke] width, only the outline.
    if (stroke != null) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeJoin = StrokeJoin.round;
    }
    canvas.drawPath(path, paint);
    if (border != null) {
      canvas.drawPath(
        path,
        Paint()
          ..color = border
          ..style = PaintingStyle.stroke
          ..strokeWidth = edgeWidth
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  /// The corner radius of every segment, at most, as a fraction of the
  /// ring's thickness and in dp; and as a fraction of the segment's shorter
  /// side, so that a small block of the strobe stays a block. Soft, but
  /// still a slice of the ring (10 December 2026).
  static const cornerFraction = 0.10;
  static const cornerMax = 6.0;
  static const cornerOfSide = 0.2;

  /// The same limit for a corner asked for: nearly half the side is a pill.
  static const askedCornerOfSide = 0.4;

  /// The corners towards the centre, as a fraction of the outer ones:
  /// smaller, so that the inner edge reads as one circle.
  static const innerCorner = 0.7;

  /// A ring segment with rounded corners, from angle [a0] (0 is the right,
  /// as for [Canvas]) across [sweep], between radii [rIn] and [rOut].
  Path roundedSegment(
    double a0,
    double sweep,
    double rIn,
    double rOut, {
    double? corner,
  }) {
    final a1 = a0 + sweep;
    final side = math.min(rOut - rIn, rIn * sweep);
    final cOut = corner == null
        ? math.min(
            math.min((rOut - rIn) * cornerFraction, cornerMax),
            side * cornerOfSide,
          )
        : math.min(corner, side * askedCornerOfSide);
    final cIn = cOut * innerCorner;
    Offset at(double r, double a) =>
        center + Offset(math.cos(a), math.sin(a)) * r;
    final dOut = cOut / rOut, dIn = cIn / rIn;
    final first = at(rOut, a0 + dOut);
    final path = Path()..moveTo(first.dx, first.dy);
    // Each corner is a curve that touches both edges, with its control
    // point on the sharp corner it replaces.
    void round(Offset via, Offset to) =>
        path.quadraticBezierTo(via.dx, via.dy, to.dx, to.dy);
    void line(Offset to) => path.lineTo(to.dx, to.dy);
    path.arcTo(
      Rect.fromCircle(center: center, radius: rOut),
      a0 + dOut,
      sweep - 2 * dOut,
      false,
    );
    round(at(rOut, a1), at(rOut - cOut, a1));
    line(at(rIn + cIn, a1));
    round(at(rIn, a1), at(rIn, a1 - dIn));
    path.arcTo(
      Rect.fromCircle(center: center, radius: rIn),
      a1 - dIn,
      -(sweep - 2 * dIn),
      false,
    );
    round(at(rIn, a0), at(rIn + cIn, a0));
    line(at(rOut - cOut, a0));
    round(at(rOut, a0), first);
    return path..close();
  }

  /// Where the middle of a segment centred on [angle] sits (0 is the top,
  /// clockwise).
  Offset ringPoint(double angle) {
    final r = (ringInner + ringOuter) / 2;
    return center + Offset(math.sin(angle), -math.cos(angle)) * r;
  }

  /// Which of [count] equal segments, the first one centred at the top, the
  /// point [at] falls in, by its angle alone.
  int segmentAt(Offset at, int count) {
    final d = at - center;
    final turn = math.atan2(d.dx, -d.dy) / (2 * math.pi);
    return (turn * count).round() % count;
  }

  /// Thickness of the ring.
  double get ringWidth => ringOuter - ringInner;
}
