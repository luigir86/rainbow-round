import 'package:material_ui/material_ui.dart';

/// The style sheet, made as Low End's (`LowEndType`, `LowEndShape`): the
/// few sizes the screens are made from. The written version, with what each
/// is for, is `docs/style.md`; `test/style_test.dart` keeps font sizes from
/// being written anywhere else.
abstract final class RoundType {
  /// The one font: Google Sans Flex, with its strokes and corners round.
  static const family = 'GoogleSansFlexRounded';

  static const display = 45.0;

  /// The name of a note on the circle.
  static const headline = 28.0;
  static const title = 22.0;

  /// The lines of the settings.
  static const body = 16.0;

  /// The names of the groups of the settings, the hints.
  static const caption = 14.0;

  /// The smallest text anywhere: nothing is set smaller.
  static const small = 13.0;

  /// Every role of Material's text theme has one of the sizes above, so a
  /// Material component never falls back to a size of its own.
  static const textTheme = TextTheme(
    displayLarge: TextStyle(fontSize: display),
    displayMedium: TextStyle(fontSize: display),
    displaySmall: TextStyle(fontSize: display),
    headlineLarge: TextStyle(fontSize: headline),
    headlineMedium: TextStyle(fontSize: headline),
    headlineSmall: TextStyle(fontSize: headline),
    titleLarge: TextStyle(fontSize: title),
    titleMedium: TextStyle(fontSize: body),
    titleSmall: TextStyle(fontSize: caption),
    bodyLarge: TextStyle(fontSize: body),
    bodyMedium: TextStyle(fontSize: caption),
    labelLarge: TextStyle(fontSize: caption),
    bodySmall: TextStyle(fontSize: small),
    labelMedium: TextStyle(fontSize: small),
    labelSmall: TextStyle(fontSize: small),
  );
}

/// Shapes and sizes of the controls: the corners are steps of Material's
/// own scale (16 large, 28 extra large).
abstract final class RoundShape {
  /// Corner radius of the fields and of the chosen line of a menu.
  static const fieldRadius = 16.0;

  /// Corner radius of cards, menus and groups of settings.
  static const radius = 28.0;

  /// A space of the staff under the circle: the room between two lines.
  static const staffSpace = 12.0;
}
