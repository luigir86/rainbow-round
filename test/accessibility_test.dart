import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainbow_round/app/palette.dart';
import 'package:rainbow_round/app/rainbow_app.dart';
import 'package:rainbow_round/app/settings.dart';
import 'package:rainbow_round/app/settings_page.dart';
import 'package:rainbow_round/app/theme.dart';
import 'package:rainbow_round/audio/note_player.dart';
import 'package:rainbow_round/l10n/app_localizations.dart';
import 'package:rainbow_round/widgets/rainbow_circle.dart';

/// The screens against Flutter's accessibility guidelines, as in Low End:
/// touch targets of at least 48 dp, a label on everything that can be
/// touched, and the contrast of texts that WCAG 2.1 AA asks.
Future<void> expectAccessible(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

void main() {
  void phone(WidgetTester tester, {double textScale = 1}) {
    tester.view.physicalSize = const Size(360, 780) * 3;
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    tester.platformDispatcher.localesTestValue = [const Locale('it')];
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
  }

  for (final instrument in Instrument.values) {
    testWidgets('the ${instrument.name}, waiting and played', (tester) async {
      final handle = tester.ensureSemantics();
      phone(tester);
      final settings = AppSettings()..instrument = instrument;
      await tester.pumpWidget(
        RainbowApp(settings: settings, player: SilentNotePlayer()),
      );
      await tester.pump();
      await expectAccessible(tester);
      if (instrument == Instrument.circle) {
        await tester.tapAt(tester.getCenter(find.byType(RainbowCircle)));
        await tester.pump(const Duration(seconds: 3));
        await expectAccessible(tester);
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
      handle.dispose();
    });
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets('the settings and their menu, text at $scale', (tester) async {
      final handle = tester.ensureSemantics();
      phone(tester, textScale: scale);
      await tester.pumpWidget(
        MaterialApp(
          theme: RoundTheme.of(RoundPalettes.standard),
          locale: const Locale('it'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SettingsPage(settings: AppSettings()),
        ),
      );
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      await tester.tap(find.text('ASCOLTA E RIPETI'));
      await tester.pumpAndSettle();
      expect(find.text('GIOCO LIBERO'), findsOneWidget);
      await expectAccessible(tester);
      handle.dispose();
    });
  }
}
