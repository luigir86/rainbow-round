import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainbow_round/app/theme.dart';

double contrast(Color a, Color b) {
  final l1 = a.computeLuminance(), l2 = b.computeLuminance();
  final hi = l1 > l2 ? l1 : l2, lo = l1 > l2 ? l2 : l1;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  final colors = RoundTheme.dark.extension<RoundColors>()!;

  test('the note names read on every slice (4.5 : 1)', () {
    for (var i = 0; i < 7; i++) {
      expect(
        contrast(RoundColors.inkOn(colors.notes[i]), colors.notes[i]),
        greaterThanOrEqualTo(4.5),
        reason: 'slice $i',
      );
      expect(
        // Lit, the slice is bigger and brief: large text asks 3 : 1.
        contrast(RoundColors.inkOn(colors.lit(i)), colors.lit(i)),
        greaterThanOrEqualTo(3),
        reason: 'slice $i lit',
      );
    }
  });

  test('every slice stands out from the ground (3 : 1)', () {
    for (var i = 0; i < 7; i++) {
      expect(
        contrast(colors.notes[i], Palette.ebony),
        greaterThanOrEqualTo(3),
        reason: 'slice $i',
      );
    }
  });

  test('neighbours differ in lightness, for colour-blind eyes too', () {
    // C to B; the B and the C, both dark, are the one pair that cannot.
    for (var i = 0; i < 6; i++) {
      final a = colors.notes[i], b = colors.notes[i + 1];
      expect(contrast(a, b), greaterThanOrEqualTo(2.4), reason: '$i');
    }
  });

  test('what cannot be played is seen, and its name read, on the disc', () {
    expect(contrast(colors.edge, colors.disc), greaterThanOrEqualTo(3));
    expect(contrast(colors.asleepInk, colors.disc), greaterThanOrEqualTo(4.5));
  });

  test('bronze and ivory, and what is written on them', () {
    for (final (fill, ink) in [
      (colors.pressFill, colors.onPressFill),
      (colors.activeFill, colors.onActiveFill),
    ]) {
      expect(contrast(fill, colors.disc), greaterThanOrEqualTo(3));
      expect(contrast(fill, ink), greaterThanOrEqualTo(4.5));
    }
  });
}
