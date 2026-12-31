import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'palette.dart';
import 'style.dart';

/// The colours that are the same in every theme ([RoundPalettes]).
///
/// Always dark and flat. The structure is Low End's, with its rule that
/// each colour means one thing: one for **what can be touched**, one for
/// **what is active**, and a colour of the rainbow is always a note.
abstract final class NoteColors {
  /// The names on the light notes and on the dark ones.
  static const inkOnLight = Color(0xFF1B1D2A);
  static const inkOnDark = Color(0xFFFAF7F0);

  /// The cross over a wrong note.
  static const error = Color(0xFFFF5F56);

  /// The notes from C to B, round the rainbow with no orange (too close
  /// to the red of the C): red, yellow, green, turquoise, blue, lavender
  /// and magenta. Dark and light take turns, so that two neighbours differ
  /// in lightness as well as in hue: that is what tells them apart for a
  /// colour-blind child. Seven is odd, so round the circle one pair has
  /// to break the turns: the magenta of the B and the red of the C, both
  /// dark, which the blue in the magenta keeps apart for colour-blind
  /// eyes as well.
  static const rainbow = [
    Color(0xFFCB3431), // C, dark red
    Color(0xFFFFD54F), // D, light yellow
    Color(0xFF237A35), // E, dark green
    Color(0xFF6FD3E0), // F, light turquoise
    Color(0xFF2A68CC), // G, dark blue
    Color(0xFFC3B1FF), // A, light lavender
    Color(0xFFB53C8B), // B, dark magenta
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
    required this.edge,
    required this.edgeOff,
    required this.asleepInk,
    required this.notes,
  });

  /// The disc of the circle: the ground itself.
  final Color disc;

  /// What is there to be touched: the middle with the ear.
  final Color pressFill;
  final Color onPressFill;

  /// What is active: the star at the end, the note to play now.
  final Color activeFill;
  final Color onActiveFill;

  /// The edge of a slice that cannot be played now (3 : 1 on the disc).
  final Color edge;

  /// The edge of a slice switched off in the settings: barely there.
  final Color edgeOff;

  /// The name on a slice that cannot be played now (4.5 : 1 on the disc).
  final Color asleepInk;

  /// The colour of each of the seven notes, from C to B.
  final List<Color> notes;

  static RoundColors of(BuildContext context) =>
      Theme.of(context).extension<RoundColors>()!;

  /// [note] under a finger: lighter, as if a light came on under it.
  Color lit(int note) => Color.lerp(notes[note], Colors.white, 0.5)!;

  /// The ink that reads best on [background]: the name of a note on its
  /// colour, light on the dark notes and dark on the light ones.
  static Color inkOn(Color background) => _readableOn(background);

  @override
  RoundColors copyWith({
    Color? disc,
    Color? pressFill,
    Color? onPressFill,
    Color? activeFill,
    Color? onActiveFill,
    Color? edge,
    Color? edgeOff,
    Color? asleepInk,
    List<Color>? notes,
  }) => RoundColors(
    disc: disc ?? this.disc,
    pressFill: pressFill ?? this.pressFill,
    onPressFill: onPressFill ?? this.onPressFill,
    activeFill: activeFill ?? this.activeFill,
    onActiveFill: onActiveFill ?? this.onActiveFill,
    edge: edge ?? this.edge,
    edgeOff: edgeOff ?? this.edgeOff,
    asleepInk: asleepInk ?? this.asleepInk,
    notes: notes ?? this.notes,
  );

  @override
  RoundColors lerp(RoundColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return RoundColors(
      disc: mix(disc, other.disc),
      pressFill: mix(pressFill, other.pressFill),
      onPressFill: mix(onPressFill, other.onPressFill),
      activeFill: mix(activeFill, other.activeFill),
      onActiveFill: mix(onActiveFill, other.onActiveFill),
      edge: mix(edge, other.edge),
      edgeOff: mix(edgeOff, other.edgeOff),
      asleepInk: mix(asleepInk, other.asleepInk),
      notes: [
        for (var i = 0; i < notes.length; i++) mix(notes[i], other.notes[i]),
      ],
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

  static final _themes = {
    for (final p in RoundPalettes.values) p: _forPalette(p.colors),
  };

  /// The theme of [palette], as chosen in the settings.
  static ThemeData of(RoundPalettes palette) => _themes[palette]!;

  /// The whole theme from the colours of [p]. The amounts of tint in every
  /// shade are Low End's (`LowEndTheme.forPalette`).
  static ThemeData _forPalette(RoundPalette p) {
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
        edge: shade(0.585),
        edgeOff: shade(0.18),
        asleepInk: shade(0.76),
        notes: NoteColors.rainbow,
      ),
    );
  }

  static ThemeData _build(ColorScheme scheme, RoundColors colors) {
    return ThemeData(
      // Edwin (SIL OFL), the font of Low End, bundled in assets/fonts.
      fontFamily: 'Edwin',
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
          fontFamily: 'Edwin',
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
