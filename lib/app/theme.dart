import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'palette.dart';
import 'style.dart';

/// The colours of the notes, and what is drawn on them.
///
/// Always dark and flat. The structure is Low End's, with its rule that
/// each colour means one thing: one for **what can be touched**, one for
/// **what is active**, and a colour of the rainbow is always a note.
abstract final class NoteColors {
  /// What is written on a light fill and on a dark one that is not a note.
  static const inkOnLight = Color(0xFF1B1D2A);
  static const inkOnDark = Color(0xFFFAF7F0);

  /// The cross over a wrong note: a full red, the only one on the screen, so
  /// that it stands out on the red of the C too.
  static const error = Color(0xFFEB3B41);

  /// The notes from C to B, round the rainbow in pastels, in the colours
  /// schools use for them the world over (Boomwhackers: C red, D orange,
  /// E yellow, F green, G teal, A indigo, B violet; Luigi, 1/1).
  ///
  /// Made as Material makes its tonal palettes: in HCT, all with nearly the
  /// same chroma (42, less where a light tone cannot hold it), so that no
  /// note shouts over the others, and light (tones 74 to 92). The tones
  /// are not all the same on purpose: with one tone, neighbours become one
  /// colour to eyes that do not see red or green. A deeper and a lighter
  /// note take turns instead (`theme_test.dart`).
  static const rainbow = [
    Color(0xFFFFA399), // C, red
    Color(0xFFFFC698), // D, orange
    Color(0xFFFFE88A), // E, yellow
    Color(0xFFA1D48A), // F, green
    Color(0xFF83EFE5), // G, teal
    Color(0xFFA5B2FC), // A, indigo
    Color(0xFFE6C5FF), // B, violet
  ];

  /// Each note while a finger plays it: the same hue, a little fuller and
  /// 14 tones deeper.
  static const played = [
    Color(0xFFE87367), // C, red
    Color(0xFFE89951), // D, orange
    Color(0xFFDDC034), // E, yellow
    Color(0xFF69B24E), // F, green
    Color(0xFF00CBC1), // G, teal
    Color(0xFF788CF4), // A, indigo
    Color(0xFFC897F1), // B, violet
  ];

  /// The name of each note on its colour: the same hue at tone 20 (18 on the red and the indigo), as
  /// Material writes on a colour of a dark theme.
  static const inks = [
    Color(0xFF59100D), // C, red
    Color(0xFF4C2700), // D, orange
    Color(0xFF3A3000), // E, yellow
    Color(0xFF0B3900), // F, green
    Color(0xFF003734), // G, teal
    Color(0xFF0F2274), // A, indigo
    Color(0xFF45196A), // B, violet
  ];
}

/// Colours the Material scheme has no name for.
@immutable
class RoundColors extends ThemeExtension<RoundColors> {
  const RoundColors({
    required this.disc,
    required this.pressFill,
    required this.onPressFill,
    required this.activeFill,
    required this.onActiveFill,
    required this.asleep,
    required this.off,
    required this.asleepInk,
    required this.notes,
    required this.played,
    required this.inks,
  });

  /// The disc of the circle: the ground itself.
  final Color disc;

  /// What is there to be touched: the middle with the ear.
  final Color pressFill;
  final Color onPressFill;

  /// What is active: the star at the end, the note to play now.
  final Color activeFill;
  final Color onActiveFill;

  /// The fill of a note that cannot be played now: grey, a little lighter
  /// than the ground.
  final Color asleep;

  /// The fill of a note switched off in the settings: barely there.
  final Color off;

  /// The name on a slice that cannot be played now (4.5 : 1 on [asleep]).
  final Color asleepInk;

  /// The colour of each of the seven notes, from C to B: at rest, under a
  /// finger, and of its name.
  final List<Color> notes;
  final List<Color> played;
  final List<Color> inks;

  static RoundColors of(BuildContext context) =>
      Theme.of(context).extension<RoundColors>()!;

  @override
  RoundColors copyWith({
    Color? disc,
    Color? pressFill,
    Color? onPressFill,
    Color? activeFill,
    Color? onActiveFill,
    Color? asleep,
    Color? off,
    Color? asleepInk,
    List<Color>? notes,
    List<Color>? played,
    List<Color>? inks,
  }) => RoundColors(
    disc: disc ?? this.disc,
    pressFill: pressFill ?? this.pressFill,
    onPressFill: onPressFill ?? this.onPressFill,
    activeFill: activeFill ?? this.activeFill,
    onActiveFill: onActiveFill ?? this.onActiveFill,
    asleep: asleep ?? this.asleep,
    off: off ?? this.off,
    asleepInk: asleepInk ?? this.asleepInk,
    notes: notes ?? this.notes,
    played: played ?? this.played,
    inks: inks ?? this.inks,
  );

  @override
  RoundColors lerp(RoundColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    List<Color> mixAll(List<Color> a, List<Color> b) => [
      for (final (i, color) in a.indexed) mix(color, b[i]),
    ];
    return RoundColors(
      disc: mix(disc, other.disc),
      pressFill: mix(pressFill, other.pressFill),
      onPressFill: mix(onPressFill, other.onPressFill),
      activeFill: mix(activeFill, other.activeFill),
      onActiveFill: mix(onActiveFill, other.onActiveFill),
      asleep: mix(asleep, other.asleep),
      off: mix(off, other.off),
      asleepInk: mix(asleepInk, other.asleepInk),
      notes: mixAll(notes, other.notes),
      played: mixAll(played, other.played),
      inks: mixAll(inks, other.inks),
    );
  }
}

abstract final class RoundTheme {
  /// The status bar and the navigation bar: see-through, the app drawn
  /// under them from edge to edge, light icons on the dark screen.
  static const systemBars = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.light,
    systemNavigationBarContrastEnforced: false,
  );

  /// The one theme of the app.
  static final dark = forPalette(RoundPalette.anthracite);

  /// The whole theme from the colours of [p]. The amounts of tint in every
  /// shade are Low End's (`LowEndTheme.forPalette`).
  static ThemeData forPalette(RoundPalette p) {
    Color shade(double amount) => Color.lerp(p.ground, p.tint, amount)!;
    final ground = p.ground;
    final ink = p.ink;
    final onActive = _readableOn(p.active);
    return _build(
      ColorScheme(
        brightness: Brightness.dark,
        primary: ink,
        onPrimary: ground,
        primaryContainer: p.active,
        onPrimaryContainer: onActive,
        secondary: p.active,
        onSecondary: onActive,
        secondaryContainer: p.active,
        onSecondaryContainer: onActive,
        error: NoteColors.error,
        onError: ground,
        surface: ground,
        onSurface: ink,
        onSurfaceVariant: shade(0.76),
        surfaceContainerLowest: ground,
        surfaceContainerLow: shade(0.02),
        surfaceContainer: shade(0.02),
        surfaceContainerHigh: shade(0.06),
        surfaceContainerHighest: shade(0.1),
        outline: shade(0.585),
        outlineVariant: shade(0.18),
      ),
      RoundColors(
        disc: ground,
        pressFill: p.touch,
        onPressFill: _readableOn(p.touch),
        activeFill: p.active,
        onActiveFill: onActive,
        asleep: shade(0.12),
        off: shade(0.04),
        asleepInk: shade(0.76),
        notes: NoteColors.rainbow,
        played: NoteColors.played,
        inks: NoteColors.inks,
      ),
    );
  }

  static ThemeData _build(ColorScheme scheme, RoundColors colors) {
    return ThemeData(
      // Google Sans Flex with round ends (SIL OFL), in assets/fonts.
      fontFamily: RoundType.family,
      colorScheme: scheme,
      textTheme: RoundType.textTheme,
      scaffoldBackgroundColor: scheme.surface,
      // Android's own page transition, without pictures of the pages: they
      // showed empty frames on Luigi's phone in Low End.
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          ...const PageTransitionsTheme().builders,
          TargetPlatform.android: const PredictiveBackPageTransitionsBuilder(
            allowSnapshotting: false,
          ),
        },
      ),
      extensions: [colors],
      appBarTheme: AppBarTheme(
        systemOverlayStyle: systemBars,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: RoundType.family,
          fontSize: RoundType.title,
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
      // The menu of every choice: round corners, on the raised surface.
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RoundShape.radius),
        ),
        elevation: 3,
        menuPadding: const EdgeInsets.symmetric(vertical: 8),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        strokeCap: StrokeCap.round,
      ),
      // Buttons are pills that square off while pressed: Material 3
      // Expressive's own shapes, never set by hand.
      filledButtonTheme: FilledButtonThemeData(
        variant: StyleVariant.material3Expressive,
        style: FilledButton.styleFrom(
          backgroundColor: colors.pressFill,
          foregroundColor: colors.onPressFill,
        ),
      ),
    );
  }
}

/// The dark or the light ink, whichever reads better on [background].
Color _readableOn(Color background) {
  double ratio(Color a, Color b) {
    final l1 = a.computeLuminance(), l2 = b.computeLuminance();
    final hi = l1 > l2 ? l1 : l2, lo = l1 > l2 ? l2 : l1;
    return (hi + 0.05) / (lo + 0.05);
  }

  return ratio(background, NoteColors.inkOnLight) >=
          ratio(background, NoteColors.inkOnDark)
      ? NoteColors.inkOnLight
      : NoteColors.inkOnDark;
}
