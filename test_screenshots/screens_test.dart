// Renders the screen in a few states to PNG files, for looking at the
// design without a phone:
//   flutter test test_screenshots --update-goldens
// The images land in test_screenshots/goldens/ (not committed).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainbow_round/app/rainbow_app.dart';
import 'package:rainbow_round/app/settings.dart';
import 'package:rainbow_round/audio/note_player.dart';
import 'package:rainbow_round/game/game_controller.dart';
import 'package:rainbow_round/game/notes.dart';
import 'package:rainbow_round/game/songs.dart';
import 'package:rainbow_round/widgets/rainbow_circle.dart';
import 'package:rainbow_round/widgets/xylophone.dart';

Future<void> loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(
      Future.value(ByteData.sublistView(File(f).readAsBytesSync())),
    );
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    await loadFont('GoogleSansFlexRounded', [
      for (final weight in ['Regular', 'Medium', 'Bold'])
        'assets/fonts/GoogleSansFlexRounded-$weight.ttf',
    ]);
    await loadFont('Leland', ['assets/fonts/Leland.otf']);
    final sdk = File(Platform.resolvedExecutable)
        .parent
        .parent
        .parent
        .parent
        .parent
        .parent;
    await loadFont('MaterialIcons', [
      '${sdk.path}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
  });

  Future<void> shoot(
    WidgetTester tester,
    String name,
    Future<void> Function(SilentNotePlayer player) steps, {
    AppSettings? settings,
    Size size = const Size(412, 915),
  }) async {
    tester.view.physicalSize = size * 2.625;
    tester.view.devicePixelRatio = 2.625;
    tester.platformDispatcher.localesTestValue = [const Locale('it')];
    addTearDown(tester.view.reset);
    final player = SilentNotePlayer();
    await tester.pumpWidget(
      RainbowApp(settings: settings ?? AppSettings(), player: player),
    );
    await tester.pump();
    await steps(player);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.png'),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  }

  Offset sliceAt(WidgetTester tester, int note) {
    final box = tester.getRect(find.byType(RainbowCircle));
    return box.center +
        Offset.fromDirection(
          CircleGeometry.angleOf(note, 7),
          box.width / 2 * CircleGeometry.label,
        );
  }

  testWidgets('ready', (tester) => shoot(tester, '1_ready', (_) async {}));

  testWidgets(
    'listen',
    (tester) => shoot(tester, '2_listen', (_) async {
      await tester.tapAt(tester.getCenter(find.byType(RainbowCircle)));
      await tester.pump(
        GameController.leadIn + GameController.noteStep + Durations.short1,
      );
    }),
  );

  testWidgets(
    'your turn',
    (tester) => shoot(tester, '3_your_turn', (player) async {
      await tester.tapAt(tester.getCenter(find.byType(RainbowCircle)));
      await tester.pump(const Duration(seconds: 3));
      final first = player.played.first;
      final g = await tester.startGesture(sliceAt(tester, first));
      await tester.pump(const Duration(milliseconds: 50));
      await g.up();
    }),
  );

  testWidgets(
    'oops, then waiting for the middle',
    (tester) => shoot(tester, '4_oops', (player) async {
      await tester.tapAt(tester.getCenter(find.byType(RainbowCircle)));
      await tester.pump(const Duration(seconds: 3));
      final first = player.played.first;
      await tester.tapAt(sliceAt(tester, first));
      await tester.pump(const Duration(milliseconds: 300));
      final wrong = (player.played[1] + 1) % 7;
      await tester.tapAt(sliceAt(tester, wrong));
      await tester.pump(GameController.lockout);
    }),
  );

  testWidgets(
    'success, at the end of the game',
    (tester) => shoot(
      tester,
      '5_success',
      (player) async {
        await tester.tapAt(tester.getCenter(find.byType(RainbowCircle)));
        await tester.pump(const Duration(seconds: 4));
        for (final n in List.of(player.played)) {
          await tester.tapAt(sliceAt(tester, n));
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pump(const Duration(milliseconds: 500));
      },
      settings: AppSettings()
        ..startLength = 4
        ..longest = 4,
    ),
  );

  for (final (name, size, instrument) in const [
    ('11_eight', Size(412, 915), Instrument.circle),
    ('12_eight_small', Size(360, 640), Instrument.circle),
    ('13_eight_landscape', Size(915, 412), Instrument.circle),
    ('14_eight_xylophone', Size(412, 915), Instrument.xylophone),
    ('15_eight_xylophone_landscape', Size(915, 412), Instrument.xylophone),
  ]) {
    testWidgets(
      name,
      (tester) => shoot(
        tester,
        name,
        (player) async {
          final circle = instrument == Instrument.circle;
          final box = tester.getRect(
            circle ? find.byType(RainbowCircle) : find.byType(Xylophone),
          );
          final bars = XylophoneGeometry(box.size, 7);
          await tester.tapAt(
            circle ? box.center : box.topLeft + bars.button.center,
          );
          // From four notes up to eight, and five of these repeated.
          for (var length = 4; length <= 8; length++) {
            await tester.pump(const Duration(seconds: 10));
            final heard = player.played.sublist(player.played.length - length);
            for (final n in heard.take(length == 8 ? 5 : length)) {
              await tester.tapAt(
                circle ? sliceAt(tester, n) : box.topLeft + bars.bar(n).center,
              );
              await tester.pump(const Duration(milliseconds: 100));
            }
          }
          await tester.pump(const Duration(milliseconds: 500));
        },
        settings: AppSettings()
          ..startLength = 4
          ..instrument = instrument,
        size: size,
      ),
    );
  }

  // Songs, near their end: [played] notes of the last round repeated.
  for (final (name, size, song, played, labels) in const [
    ('16_song_row', Size(412, 915), Song.rowYourBoat, 4, NoteLabels.solfege),
    ('17_song_ode', Size(412, 915), Song.odeToJoy, 9, NoteLabels.solfege),
    ('18_song_ode_small', Size(360, 640), Song.odeToJoy, 9, NoteLabels.solfege),
    (
      '19_song_birthday',
      Size(412, 915),
      Song.happyBirthday,
      3,
      NoteLabels.letters,
    ),
    (
      '20_song_ode_landscape',
      Size(915, 412),
      Song.odeToJoy,
      9,
      NoteLabels.solfege,
    ),
  ]) {
    testWidgets(
      name,
      (tester) => shoot(
        tester,
        name,
        (player) async {
          await tester.tapAt(tester.getCenter(find.byType(RainbowCircle)));
          final beats = song.beats;
          for (var length = 4; length <= beats.length; length++) {
            await tester.pump(const Duration(seconds: 20));
            final notes = beats.take(length).expand((b) => b).length;
            final heard = player.played.sublist(player.played.length - notes);
            final last = length == beats.length;
            for (final n in heard.take(last ? played : notes)) {
              await tester.tapAt(sliceAt(tester, n));
              await tester.pump(const Duration(milliseconds: 100));
            }
          }
          await tester.pump(const Duration(milliseconds: 500));
        },
        settings: AppSettings()
          ..startLength = 4
          ..labels = labels
          ..song = song,
        size: size,
      ),
    );
  }

  testWidgets(
    'free with letters and four slices',
    (tester) => shoot(
      tester,
      '6_free',
      (_) async {
        await tester.startGesture(sliceAt(tester, 2));
        await tester.pump(const Duration(milliseconds: 50));
      },
      settings: AppSettings()
        ..mode = GameMode.free
        ..labels = NoteLabels.letters
        ..activeCount = 4,
    ),
  );

  testWidgets(
    'landscape',
    (tester) => shoot(tester, '7_landscape', (player) async {
      await tester.tapAt(tester.getCenter(find.byType(RainbowCircle)));
      await tester.pump(const Duration(seconds: 3));
    }, size: const Size(915, 412)),
  );

  testWidgets(
    'settings',
    (tester) => shoot(tester, '8_settings', (_) async {
      final g = await tester.startGesture(
        tester.getCenter(find.byIcon(Icons.settings_outlined)),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      await g.up();
      await tester.pumpAndSettle();
    }),
  );

  testWidgets(
    'xylophone your turn',
    (tester) => shoot(tester, '9_xylophone', (player) async {
      final box = tester.getRect(find.byType(Xylophone));
      final geometry = XylophoneGeometry(box.size, 7);
      await tester.tapAt(box.topLeft + geometry.button.center);
      await tester.pump(const Duration(seconds: 3));
    }, settings: AppSettings()..instrument = Instrument.xylophone),
  );

  testWidgets(
    'xylophone free, landscape',
    (tester) => shoot(
      tester,
      '10_xylophone_landscape',
      (_) async {
        final box = tester.getRect(find.byType(Xylophone));
        final geometry = XylophoneGeometry(box.size, 7);
        await tester.startGesture(box.topLeft + geometry.bar(4).center);
        await tester.pump(const Duration(milliseconds: 50));
      },
      settings: AppSettings()
        ..mode = GameMode.free
        ..instrument = Instrument.xylophone,
      size: const Size(915, 412),
    ),
  );
}
