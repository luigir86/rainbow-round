import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainbow_round/app/theme.dart';

double contrast(Color a, Color b) {
  final l1 = a.computeLuminance(), l2 = b.computeLuminance();
  final hi = l1 > l2 ? l1 : l2, lo = l1 > l2 ? l2 : l1;
  return (hi + 0.05) / (lo + 0.05);
}

/// How each kind of eyes sees linear red, green and blue (Machado, Oliveira
/// and Fernandes, 2009, at full strength).
const _eyes = {
  'normal': [
    [1.0, 0.0, 0.0],
    [0.0, 1.0, 0.0],
    [0.0, 0.0, 1.0],
  ],
  'no red': [
    [0.152286, 1.052583, -0.204868],
    [0.114503, 0.786281, 0.099216],
    [-0.003882, -0.048116, 1.051998],
  ],
  'no green': [
    [0.367322, 0.860646, -0.227968],
    [0.280085, 0.672501, 0.047413],
    [-0.011820, 0.042940, 0.968881],
  ],
  'no blue': [
    [1.255528, -0.076749, -0.178779],
    [-0.078411, 0.930809, 0.147602],
    [0.004733, 0.691367, 0.303900],
  ],
};

/// The distance between two colours in OKLab, as [eyes] see them: 0 is the
/// same, 1 is black and white.
double _distance(Color a, Color b, List<List<double>> eyes) {
  List<double> lab(Color c) {
    final linear = [
      for (final v in [c.r, c.g, c.b])
        v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4) * 1.0,
    ];
    double mix(List<double> row, List<double> of) =>
        row[0] * of[0] + row[1] * of[1] + row[2] * of[2];
    final seen = [for (final row in eyes) math.max(0.0, mix(row, linear))];
    final cones = [
      for (final row in const [
        [0.4122214708, 0.5363325363, 0.0514459929],
        [0.2119034982, 0.6806995451, 0.1073969566],
        [0.0883024619, 0.2817188376, 0.6299787005],
      ])
        math.pow(mix(row, seen), 1 / 3) * 1.0,
    ];
    return [
      for (final row in const [
        [0.2104542553, 0.7936177850, -0.0040720468],
        [1.9779984951, -2.4285922050, 0.4505937099],
        [0.0259040371, 0.7827717662, -0.8086757660],
      ])
        mix(row, cones),
    ];
  }

  final x = lab(a), y = lab(b);
  return math.sqrt(
    [for (var i = 0; i < 3; i++) math.pow(x[i] - y[i], 2)]
        .reduce((s, v) => s + v),
  );
}

void main() {
  final theme = RoundTheme.dark;
  final colors = theme.extension<RoundColors>()!;

  test('the note names read on every slice, played or not (4.5 : 1)', () {
    for (var i = 0; i < 7; i++) {
      for (final fill in [colors.notes[i], colors.played[i]]) {
        expect(
          contrast(colors.inks[i], fill),
          greaterThanOrEqualTo(4.5),
          reason: 'slice $i',
        );
      }
    }
  });

  test('a note under a finger is told from the same note at rest', () {
    for (final MapEntry(key: eyes, value: seen) in _eyes.entries) {
      for (var i = 0; i < 7; i++) {
        expect(
          _distance(colors.notes[i], colors.played[i], seen),
          greaterThanOrEqualTo(0.1),
          reason: '$i, $eyes',
        );
      }
    }
  });

  test('every slice stands out from the ground (3 : 1)', () {
    for (var i = 0; i < 7; i++) {
      expect(
        contrast(colors.notes[i], colors.disc),
        greaterThanOrEqualTo(3),
        reason: 'slice $i',
      );
    }
  });

  test('neighbours are told apart, by colour-blind eyes too', () {
    for (final MapEntry(key: eyes, value: seen) in _eyes.entries) {
      for (var i = 0; i < 7; i++) {
        expect(
          _distance(colors.notes[i], colors.notes[(i + 1) % 7], seen),
          greaterThanOrEqualTo(0.049),
          reason: '$i and the next, $eyes',
        );
      }
    }
  });

  test('the name of a note that cannot be played reads on its grey', () {
    expect(
      contrast(colors.asleepInk, colors.asleep),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('what is touched, what is active, and what is written on them', () {
    for (final (fill, ink) in [
      (colors.pressFill, colors.onPressFill),
      (colors.activeFill, colors.onActiveFill),
    ]) {
      expect(contrast(fill, colors.disc), greaterThanOrEqualTo(3));
      expect(contrast(fill, ink), greaterThanOrEqualTo(4.5));
    }
  });

  test('the hints read on the blocks of the settings (4.5 : 1)', () {
    final scheme = theme.colorScheme;
    expect(
      contrast(scheme.onSurfaceVariant, scheme.surfaceContainerHighest),
      greaterThanOrEqualTo(4.5),
    );
  });
}
