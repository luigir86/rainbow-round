import 'package:material_ui/material_ui.dart';

/// The colours a theme is made of, as Low End's `BrandPalette`: every other
/// shade (blocks, borders, muted text) is mixed from them in `theme.dart`.
/// The notes keep their own colours whatever the theme (`NoteColors`).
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
}

/// The themes, chosen in the settings. A new one is one more value here,
/// with its name in the `.arb` files; `theme_test.dart` checks that every
/// note and every text reads on it.
///
/// All dark and quiet, chosen for a child (Luigi, 31 December 2026: the
/// bronze on ebony of Low End did not suit).
enum RoundPalettes {
  /// Neutral: anthracite and light grey, so that the only colours on the
  /// screen are the notes (Luigi, 31 December 2026).
  anthracite(
    RoundPalette(
      ground: Color(0xFF1F2022),
      touch: Color(0xFFBDC2C9),
      active: Color(0xFFECEDEF),
      tint: Color(0xFFC4C8CE),
      ink: Color(0xFFEFF0F2),
    ),
  ),

  /// The night sky: deep ultramarine, and the middle is the moon.
  ultramarine(
    RoundPalette(
      ground: Color(0xFF10163A),
      touch: Color(0xFFE5D7AE),
      active: Color(0xFFD3DCF8),
      tint: Color(0xFFA9B8F0),
      ink: Color(0xFFEDF0FF),
    ),
  ),

  /// Blue and green: a night blue with a soft green to touch.
  aurora(
    RoundPalette(
      ground: Color(0xFF0B1A36),
      touch: Color(0xFF8FD3B2),
      active: Color(0xFFD5E7E6),
      tint: Color(0xFF9FC0E0),
      ink: Color(0xFFEAF3F8),
    ),
  ),

  /// The sea: deep green-blue, with a shell to touch.
  lagoon(
    RoundPalette(
      ground: Color(0xFF061F29),
      touch: Color(0xFFEBC3A9),
      active: Color(0xFFD3E8E5),
      tint: Color(0xFF9CCFD0),
      ink: Color(0xFFE8F5F4),
    ),
  );

  const RoundPalettes(this.colors);

  final RoundPalette colors;

  /// The one a new phone starts with; the launch screens of Android and of
  /// the web have its ground.
  static const standard = anthracite;
}
