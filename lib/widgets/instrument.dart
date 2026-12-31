import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app/style.dart';
import '../app/theme.dart';
import '../game/game_controller.dart';
import '../game/notes.dart';
import '../l10n/app_localizations.dart';
import 'dial.dart';

/// What the instrument on the screen shares, whatever its shape (the
/// circle or the xylophone): the game it plays and how notes are named.
abstract class InstrumentView extends StatefulWidget {
  const InstrumentView({
    super.key,
    required this.game,
    required this.labels,
    required this.spokenLabels,
  });

  final GameController game;

  /// What is written on the notes.
  final NoteLabels labels;

  /// How a screen reader names the notes, even with only the colours
  /// shown.
  final NoteLabels spokenLabels;
}

/// How the place that shows the state looks in each phase: the middle of
/// the circle, the button over the xylophone.
typedef PhaseLook = ({IconData? icon, String label, bool startable});

/// How a note is drawn now: its fill, its edge, and the ink of its
/// name, null when the name is not written.
typedef NoteLook = ({Color fill, Color edge, double edgeWidth, Color? ink});

/// The behaviour every shape shares: a note under each finger, the
/// middle that plays the sequence, the bare edges of an instrument that
/// cannot be played. Nothing moves by itself.
abstract class InstrumentViewState<T extends InstrumentView> extends State<T> {
  /// The note under each finger.
  final _fingers = <int, int>{};

  /// What is under [point] in an instrument of [size]: a note, the state
  /// (-1), or nothing (null).
  int? hitAt(Offset point, Size size);

  @override
  void initState() {
    super.initState();
    widget.game.addListener(_changed);
  }

  @override
  void didUpdateWidget(T oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.game != widget.game) {
      oldWidget.game.removeListener(_changed);
      widget.game.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    widget.game.removeListener(_changed);
    super.dispose();
  }

  /// Every finger on its own note, so several make a chord; a touch that
  /// starts and ends on the state plays the sequence.
  Widget touches(Size size, Widget child) => Listener(
    behavior: HitTestBehavior.opaque,
    onPointerDown: (event) {
      final hit = hitAt(event.localPosition, size);
      if (hit == null || hit < 0) return;
      _fingers[event.pointer] = hit;
      widget.game.press(hit);
    },
    onPointerUp: (event) => _up(event, size),
    onPointerCancel: (event) => _up(event, size),
    child: child,
  );

  void _up(PointerEvent event, Size size) {
    final note = _fingers.remove(event.pointer);
    if (note != null) {
      widget.game.release(note);
    } else if (event is PointerUpEvent &&
        hitAt(event.localPosition, size) == -1) {
      widget.game.touchMiddle();
    }
  }

  /// The middle shows an icon only when it can be touched (the ear: it
  /// plays the sequence) and for the star at the end. Otherwise it is
  /// empty: the colours of the circle say whose turn it is.
  PhaseLook look(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final phase = widget.game.phase;
    final (icon, label) = switch (phase) {
      Phase.free => (null, l10n.stateFree),
      Phase.ready => (Icons.hearing_rounded, l10n.stateReady),
      Phase.listen => (null, l10n.stateListen),
      Phase.yourTurn => (null, l10n.stateYourTurn),
      Phase.oops => (null, l10n.stateWait),
      Phase.again => (Icons.hearing_rounded, l10n.stateAgain),
      Phase.success => (Icons.star_rounded, l10n.stateWellDone),
    };
    return (icon: icon, label: label, startable: widget.game.middleStarts);
  }

  /// The colour of the middle: that of touch when it can be touched, that
  /// of what is active for the
  /// star at the end, the disc itself otherwise.
  Color middleColor(BuildContext context) {
    final colors = RoundColors.of(context);
    if (widget.game.middleStarts) return colors.pressFill;
    if (widget.game.phase == Phase.success) return colors.activeFill;
    return colors.disc;
  }

  /// The icon of the state, dark on the colour of the middle.
  Widget stateIcon(BuildContext context, double size) {
    final look = this.look(context);
    final colors = RoundColors.of(context);
    return Semantics(
      button: look.startable,
      label: look.label,
      onTap: look.startable ? widget.game.touchMiddle : null,
      excludeSemantics: true,
      child: look.icon == null
          ? SizedBox.square(dimension: size)
          : Icon(
              look.icon,
              size: size,
              color: look.startable ? colors.onPressFill : colors.onActiveFill,
            ),
    );
  }

  /// How note [i] is drawn now. While the instrument cannot be played it is
  /// only its edge, as what is off in Low End, and the note that sounds is
  /// filled with its colour; while it can, the notes have their colours and
  /// the one touched lights up. Its size never changes.
  NoteLook noteLook(int i, RoundColors colors) {
    final game = widget.game;
    const width = DialGeometry.edgeWidth;
    if (!game.isActive(i)) {
      return (
        fill: colors.disc,
        edge: colors.edgeOff,
        edgeWidth: width,
        ink: null,
      );
    }
    final lit = game.lit.contains(i);
    if (!lit && !game.playable) {
      return (
        fill: colors.disc,
        edge: colors.edge,
        edgeWidth: width,
        ink: colors.asleepInk,
      );
    }
    final touched = lit && game.playable;
    final fill = touched ? colors.lit(i) : colors.notes[i];
    return (
      fill: fill,
      edge: touched ? colors.activeFill : fill,
      edgeWidth: touched ? touchedEdge : width,
      ink: RoundColors.inkOn(fill),
    );
  }

  /// The edge of the note under a finger.
  static const touchedEdge = 4.0;
}

/// Writes the names of the notes, each in the middle of its own at [at], in
/// one size: when the widest does not fit [room] they all shrink, never past
/// the smallest size of the app.
void paintNoteNames(
  Canvas canvas, {
  required List<String?> names,
  required Offset Function(int note) at,
  required double room,
  required TextStyle style,
  required List<Color?> inks,
  required TextScaler scaler,
}) {
  TextPainter painterOf(String name, TextStyle style, TextScaler scaler) =>
      TextPainter(
        text: TextSpan(text: name, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
  var widest = 0.0;
  for (final name in names.nonNulls) {
    final painter = painterOf(name, style, scaler);
    widest = math.max(widest, painter.width);
    painter.dispose();
  }
  final fitted = widest <= room
      ? scaler
      : TextScaler.linear(
          scaler.scale(1) *
              math.max(room / widest, RoundType.small / RoundType.headline),
        );
  for (final (i, name) in names.indexed) {
    final ink = inks[i];
    if (name == null || ink == null) continue;
    final painter = painterOf(name, style.copyWith(color: ink), fitted);
    painter
      ..paint(canvas, at(i) - Offset(painter.width / 2, painter.height / 2))
      ..dispose();
  }
}
