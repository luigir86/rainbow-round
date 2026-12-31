import 'package:material_ui/material_ui.dart';

/// The colours a theme is made of, as Low End's `BrandPalette`: every other
/// shade (blocks, borders, muted text) is mixed from them in `theme.dart`.
/// The notes have their own colours (`NoteColors`), whatever the palette.
@immutable
final class RoundPalette {
  const RoundPalette({
    required this.ground,
    required this.touch,
    required this.active,
    required this.tint,
    required this.ink,
  });

  /// The ground of every screen, and the disc of the circle.
  final Color ground;

  /// What can be touched: the middle with the ear, the small titles.
  final Color touch;

  /// What is active: the note to play now, the star, the choice taken.
  final Color active;

  /// The greys are mixed from [ground] towards this.
  final Color tint;

  /// The text.
  final Color ink;

  /// The palette of the app, and the one place to change it: anthracite and
  /// light grey, neutral, so that the only colours on the screen are the
  /// notes (chosen by Luigi on 31 December 2026, over Low End's bronze on
  /// ebony and three blues). The launch screens of Android and of the web
  /// have its [ground].
  static const anthracite = RoundPalette(
    ground: Color(0xFF1F2022),
    touch: Color(0xFFBDC2C9),
    active: Color(0xFFECEDEF),
    tint: Color(0xFFC4C8CE),
    ink: Color(0xFFEFF0F2),
  );
}
