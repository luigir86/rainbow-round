import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../audio/note_player.dart';
import '../game/game_controller.dart';
import '../l10n/app_localizations.dart';
import 'round_screen.dart';
import 'settings.dart';
import 'theme.dart';

class RainbowApp extends StatefulWidget {
  const RainbowApp({super.key, required this.settings, required this.player});

  final AppSettings settings;
  final NotePlayer player;

  @override
  State<RainbowApp> createState() => _RainbowAppState();
}

class _RainbowAppState extends State<RainbowApp> {
  late final _game = GameController(
    player: widget.player,
    settings: widget.settings,
  );

  @override
  void initState() {
    super.initState();
    // The sounds load after the first frame, so the circle shows at once
    // and the first touch is already heard. A browser lets sound start only
    // after the page is touched: there they load on the first touch.
    if (!kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.player.prepare();
      });
    }
  }

  @override
  void dispose() {
    _game.dispose();
    widget.player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.settings,
    builder: (context, _) => _app(RoundTheme.of(widget.settings.palette)),
  );

  Widget _app(ThemeData theme) => MaterialApp(
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    debugShowCheckedModeBanner: false,
    theme: theme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Listener(
      onPointerDown: kIsWeb ? (_) => widget.player.prepare() : null,
      child: RoundScreen(game: _game, settings: widget.settings),
    ),
  );
}
