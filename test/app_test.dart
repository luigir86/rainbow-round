import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainbow_round/app/rainbow_app.dart';
import 'package:rainbow_round/app/settings.dart';
import 'package:rainbow_round/app/settings_page.dart';
import 'package:rainbow_round/app/theme.dart';
import 'package:rainbow_round/audio/note_player.dart';
import 'package:rainbow_round/game/game_controller.dart';
import 'package:rainbow_round/game/notes.dart';
import 'package:rainbow_round/l10n/app_localizations.dart';
import 'package:rainbow_round/widgets/rainbow_circle.dart';
import 'package:rainbow_round/widgets/sequence_tiles.dart';
import 'package:rainbow_round/widgets/xylophone.dart';

void main() {
  Future<SilentNotePlayer> pumpApp(
    WidgetTester tester, {
    AppSettings? settings,
    Locale locale = const Locale('it'),
  }) async {
    tester.platformDispatcher.localesTestValue = [locale];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final player = SilentNotePlayer();
    await tester.pumpWidget(
      RainbowApp(settings: settings ?? AppSettings(), player: player),
    );
    await tester.pump();
    return player;
  }

  /// The middle of slice [note] on screen.
  Offset sliceAt(WidgetTester tester, int note) {
    final box = tester.getRect(find.byType(RainbowCircle));
    final a = CircleGeometry.angleOf(note, 7);
    final r = box.width / 2 * CircleGeometry.label;
    return box.center + Offset.fromDirection(a, r);
  }

  testWidgets('every slice is found where it is drawn', (tester) async {
    const size = Size(300, 300);
    for (final count in const [7, 8]) {
      for (var i = 0; i < count; i++) {
        final a = CircleGeometry.angleOf(i, count);
        final p = size.center(Offset.zero) + Offset.fromDirection(a, 100);
        expect(CircleGeometry.hit(p, size, count), i);
      }
    }
    expect(CircleGeometry.hit(size.center(Offset.zero), size, 7), -1);
    expect(CircleGeometry.hit(Offset.zero, size, 7), isNull);
  });

  testWidgets('every bar of the xylophone is found where it is drawn', (
    tester,
  ) async {
    final geometry = XylophoneGeometry(const Size(400, 300), 7);
    for (var i = 0; i < 7; i++) {
      expect(geometry.hit(geometry.bar(i).center), i);
    }
    expect(geometry.hit(geometry.button.center), -1);
    // The B is the shortest bar.
    expect(geometry.bar(6).height, lessThan(geometry.bar(0).height));
  });

  testWidgets('shows the note names in Italian', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);
    expect(find.semantics.byLabel('Sol'), findsOne);
    expect(find.semantics.byLabel('Ascolta'), findsOne);
    semantics.dispose();
  });

  testWidgets('every text on the screen is in capitals', (tester) async {
    final settings = AppSettings()..mode = GameMode.free;
    await pumpApp(tester, settings: settings);
    // The names on the slices and in the tiles are painted from these.
    expect(NoteLabels.solfege.shownName(4), 'SOL');
    await tester.pumpWidget(
      MaterialApp(
        theme: RoundTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('it'),
        home: SettingsPage(settings: settings),
      ),
    );
    await tester.pump();
    for (final text in tester.widgetList<Text>(find.byType(Text))) {
      final data = text.data ?? '';
      expect(data, data.toUpperCase(), reason: data);
    }
  });

  testWidgets('free play: a touch on a slice plays its note', (tester) async {
    final settings = AppSettings()..mode = GameMode.free;
    final player = await pumpApp(tester, settings: settings);
    await tester.tapAt(sliceAt(tester, 4));
    await tester.tapAt(sliceAt(tester, 6));
    expect(player.played, [4, 6]);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('both instruments have seven notes, C to B', (tester) async {
    final semantics = tester.ensureSemantics();
    final settings = AppSettings()..mode = GameMode.free;
    await pumpApp(tester, settings: settings);
    expect(find.semantics.byLabel('Si'), findsOne);
    expect(find.semantics.byLabel('Do'), findsOne);
    settings.instrument = Instrument.xylophone;
    await tester.pump();
    expect(find.byType(Xylophone), findsOneWidget);
    expect(find.semantics.byLabel('Si'), findsOne);
    expect(find.semantics.byLabel('Do'), findsOne);
    semantics.dispose();
  });

  testWidgets('xylophone: a touch on a bar plays its note', (tester) async {
    final settings = AppSettings()
      ..mode = GameMode.free
      ..instrument = Instrument.xylophone;
    final player = await pumpApp(tester, settings: settings);
    final box = tester.getRect(find.byType(Xylophone));
    final geometry = XylophoneGeometry(box.size, 7);
    await tester.tapAt(box.topLeft + geometry.bar(0).center);
    await tester.tapAt(box.topLeft + geometry.bar(6).center);
    expect(player.played, [0, 6]);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a game: listen, repeat, a mistake, listen again', (
    tester,
  ) async {
    final player = await pumpApp(tester);
    final circle = tester.getRect(find.byType(RainbowCircle));
    expect(find.byIcon(Icons.hearing_rounded), findsOneWidget);
    await tester.tapAt(circle.center);
    await tester.pump();
    // While it plays, the middle is empty and does nothing.
    expect(find.byIcon(Icons.hearing_rounded), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    final sequence = List.of(player.played);
    expect(sequence, hasLength(2));
    for (final n in sequence) {
      await tester.tapAt(sliceAt(tester, n));
      await tester.pump(const Duration(milliseconds: 100));
    }
    // No star between rounds.
    expect(find.byIcon(Icons.star_rounded), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    final longer = player.played.skip(4).toList();
    expect(longer, hasLength(3));
    await tester.tapAt(sliceAt(tester, (longer.first + 1) % 7));
    await tester.pump();
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    await tester.pump(GameController.lockout);
    expect(find.byIcon(Icons.hearing_rounded), findsOneWidget);
    await tester.tapAt(circle.center);
    await tester.pump();
    expect(find.byIcon(Icons.close_rounded), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    expect(player.played.skip(7), longer);
  });

  testWidgets('no tile of the sequence moves while it is heard and repeated', (
    tester,
  ) async {
    final settings = AppSettings()..startLength = 4;
    final player = await pumpApp(tester, settings: settings);
    // A name can be there twice: the first tile is the leftmost.
    double first() => tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(SequenceTiles),
            matching: find.byType(Text),
          ),
        )
        .map((t) => tester.getCenter(find.byWidget(t)).dx)
        .reduce(math.min);
    await tester.tapAt(tester.getCenter(find.byType(RainbowCircle)));
    await tester.pump(GameController.leadIn);
    final place = first();
    await tester.pump(GameController.noteStep);
    expect(first(), place);
    await tester.pump(const Duration(seconds: 3));
    expect(first(), place);
    await tester.tapAt(sliceAt(tester, player.played.first));
    await tester.pump();
    expect(first(), place);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a long sequence goes on under its first note, and the circle '
      'stays where it was', (tester) async {
    tester.view.physicalSize = const Size(360, 640) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final settings = AppSettings()
      ..startLength = 4
      ..longest = 6;
    final player = await pumpApp(tester, settings: settings);
    final circle = tester.getRect(find.byType(RainbowCircle));
    List<Offset> tiles() => [
      for (final e
          in find
              .descendant(
                of: find.byType(SequenceTiles),
                matching: find.byType(Text),
              )
              .evaluate())
        tester.getCenter(find.byWidget(e.widget)),
    ];
    await tester.tapAt(circle.center);
    await tester.pump(const Duration(seconds: 4));
    final four = tiles();
    expect({for (final t in four) t.dy}, hasLength(1));
    for (final n in List.of(player.played)) {
      await tester.tapAt(sliceAt(tester, n));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(seconds: 8));
    final five = tiles();
    expect(five, hasLength(5));
    expect(five.take(4), four);
    expect(five.last.dx, moreOrLessEquals(four.first.dx, epsilon: 3));
    expect(five.last.dy, greaterThan(four.first.dy));
    expect(tester.getRect(find.byType(RainbowCircle)), circle);
  });

  testWidgets('the gear opens the settings only when held', (tester) async {
    await pumpApp(tester);
    final gear = find.byIcon(Icons.settings_outlined);
    await tester.tap(gear);
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsNothing);
    final gesture = await tester.startGesture(tester.getCenter(gear));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2100));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
    // The menu of the mode; free play has no sequences to set.
    expect(find.text('PRIMA SEQUENZA'), findsOneWidget);
    await tester.tap(find.text('ASCOLTA E RIPETI'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('GIOCO LIBERO'));
    await tester.pumpAndSettle();
    expect(find.text('GIOCO LIBERO'), findsOneWidget);
    expect(find.text('PRIMA SEQUENZA'), findsNothing);
  });

  testWidgets('fits a small phone, in both orientations, with large text', (
    tester,
  ) async {
    for (final instrument in Instrument.values) {
      for (final size in const [Size(360, 640), Size(640, 360)]) {
        tester.view.physicalSize = size * 3;
        tester.view.devicePixelRatio = 3;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        await pumpApp(tester, settings: AppSettings()..instrument = instrument);
        expect(tester.takeException(), isNull);
      }
    }
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  });
}
