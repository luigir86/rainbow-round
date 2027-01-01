import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app/rainbow_app.dart';
import 'app/settings.dart';
import 'app/theme.dart';
import 'audio/note_player.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    // In a web page Flutter shows the screen to a screen reader only when
    // asked.
    SemanticsBinding.instance.ensureSemantics();
  } else {
    // From edge to edge on every Android, as Android 15 and later always are.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(RoundTheme.systemBars);
  }
  AppSettings settings;
  try {
    settings = await AppSettings.load();
  } catch (error) {
    // Unreadable settings must never keep the app from opening.
    debugPrint('Settings could not be read: $error');
    settings = AppSettings();
  }
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Google Sans Flex',
    ], await rootBundle.loadString('assets/fonts/OFL-GoogleSansFlex.txt'));
    yield LicenseEntryWithLineBreaks([
      'Leland',
    ], await rootBundle.loadString('assets/fonts/OFL-Leland.txt'));
    yield const LicenseEntryWithLineBreaks(
      ['Salamander Grand Piano V3'],
      'Piano recordings by Alexander Holm, released into the public domain '
      'on 4 March 2022. No licence is needed to use them.',
    );
  });
  runApp(RainbowApp(settings: settings, player: PianoNotePlayer()));
}
