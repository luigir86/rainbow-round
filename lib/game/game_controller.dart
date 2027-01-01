import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../app/settings.dart';
import '../audio/note_player.dart';
import 'songs.dart';

/// Where the game is. Only in [yourTurn] (and in free play) can the
/// circle be played, and only then does it have its colours: in every
/// other phase it is only grey and touches do nothing.
enum Phase {
  /// Free play: every touch plays its note.
  free,

  /// Waiting for the middle to be touched, which plays the sequence.
  ready,

  /// The circle plays the sequence; touches do nothing.
  listen,

  /// The child repeats the sequence.
  yourTurn,

  /// A wrong note, crossed out on the staff: for a moment nothing answers.
  oops,

  /// After a mistake, waiting for the middle to be touched, which plays
  /// the same sequence again.
  again,

  /// The longest sequence was repeated: the circle celebrates, once, at
  /// the end of the game.
  success,
}

/// The rules of the circle, with no widgets: what is lit, what sounds and
/// what comes next.
class GameController extends ChangeNotifier {
  GameController({
    required this.player,
    required this.settings,
    math.Random? random,
  }) : _random = random ?? math.Random() {
    settings.addListener(_settingsChanged);
    _mode = settings.mode;
    _instrument = settings.instrument;
    _song = settings.song;
    _active = _activeFor(settings);
    _phase = _mode == GameMode.free ? Phase.free : Phase.ready;
  }

  final NotePlayer player;
  final AppSettings settings;
  final math.Random _random;

  // The pace of the game. They follow the music, not Material's motion.

  /// Silence before the sequence starts.
  static const leadIn = Duration(milliseconds: 700);

  /// From one note of the sequence to the next.
  static const noteStep = Duration(milliseconds: 750);

  /// How long a slice of the sequence stays lit.
  static const noteLit = Duration(milliseconds: 480);

  /// From the last note of the sequence to the child's turn, when the
  /// colours come back.
  static const handOver = Duration(milliseconds: 550);

  /// A touched slice stays lit at least this long, even for a quick tap.
  static const touchLit = Duration(milliseconds: 220);

  /// After a mistake, the middle does not answer for this long, so that a
  /// hand still touching does not start the sequence by chance.
  static const lockout = Duration(milliseconds: 1000);

  /// From the last right note to the next, longer sequence: the circle
  /// empties at once and stays silent for this long.
  static const betweenRounds = Duration(milliseconds: 1200);

  /// A sixteenth of a song: its quarter notes go nearly at the pace of
  /// [noteStep].
  static const sixteenth = Duration(milliseconds: 170);

  /// How much of its length a note of a song stays lit, as [noteLit] of
  /// [noteStep]: the dark rest tells two notes in a row apart.
  static const songLit = 0.7;

  /// How long the star and the lit circle stay at the end of the game.
  static const successHold = Duration(milliseconds: 3000);

  late GameMode _mode;
  late Instrument _instrument;
  late int _active;
  late Phase _phase;
  Song? _song;
  List<List<SongNote>> _songBeats = const [];
  final _sequence = <int>[];
  final _lengths = <int>[];
  final _beats = <int>[];
  int _shown = 0;
  int _done = 0;
  final _played = <int>{};
  final _held = <int, int>{};
  final _flashing = <int, int>{};
  int? _wrong;
  final _timers = <Timer>[];

  Phase get phase => _phase;
  GameMode get mode => _mode;

  /// The shape of the instrument.
  Instrument get instrument => _instrument;

  /// How many notes the instrument has.
  int get noteCount => _instrument.notes;

  /// The notes that can be played, from the C up.
  int get activeCount => _active;
  bool isActive(int note) => note < _active;

  /// The circle can be played now: it has its colours.
  bool get playable => _phase == Phase.yourTurn || _phase == Phase.free;

  /// The middle answers now, and plays the sequence.
  bool get middleStarts => _phase == Phase.ready || _phase == Phase.again;

  /// The sequence of this round, by slice.
  List<int> get sequence => List.unmodifiable(_sequence);

  /// The song being played, or null for notes picked at random.
  Song? get song => _song;

  /// How many notes each beat of [sequence] has, in order: one, or two
  /// that are drawn together. Notes picked at random have a beat each.
  List<int> get beats => List.unmodifiable(_beats);

  /// The most beats a sequence of this game will have: room is kept for
  /// them from the start.
  int get longestBeats => _song?.beats.length ?? settings.longest;

  /// How many notes of the sequence have been heard so far in this
  /// listening: their notes are shown.
  int get shown => _shown;

  /// How many notes the child has repeated right so far. After a mistake,
  /// the wrong note was the one in this place.
  int get done => _done;

  /// The slices lit now: the one the circle plays, the ones touched.
  Set<int> get lit => {..._played, ..._held.keys, ..._flashing.keys};

  /// The slice touched by mistake, crossed out in the tiles until the
  /// sequence is heard again.
  int? get wrong => _wrong;

  void _after(Duration delay, void Function() action) {
    late final Timer timer;
    timer = Timer(delay, () {
      _timers.remove(timer);
      action();
    });
    _timers.add(timer);
  }

  void _cancelTimers() {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
  }

  /// A song needs every note; otherwise only those chosen are lit.
  static int _activeFor(AppSettings settings) =>
      settings.song != null && settings.mode == GameMode.sequence
      ? settings.instrument.notes
      : math.min(settings.activeCount, settings.instrument.notes);

  void _settingsChanged() {
    if (settings.mode == _mode &&
        settings.instrument == _instrument &&
        settings.song == _song &&
        _activeFor(settings) == _active) {
      return;
    }
    _mode = settings.mode;
    _instrument = settings.instrument;
    _song = settings.song;
    _active = _activeFor(settings);
    _reset();
  }

  /// Back to the start of the mode: nothing lit, nothing playing.
  void _reset() {
    _cancelTimers();
    _clearSequence();
    _shown = 0;
    _done = 0;
    _played.clear();
    _held.clear();
    _flashing.clear();
    _wrong = null;
    _phase = _mode == GameMode.free ? Phase.free : Phase.ready;
    notifyListeners();
  }

  /// The middle of the circle was touched. It does one thing only: it
  /// plays the sequence, a new one at the start of a game, the same one
  /// after a mistake. At any other moment it does nothing.
  void touchMiddle() {
    switch (_phase) {
      case Phase.ready:
        _clearSequence();
        _songBeats = _song?.beats ?? const [];
        for (var i = 0; i < settings.startLength && !_complete; i++) {
          _addBeat();
        }
        _listen(leadIn);
      case Phase.again:
        _listen(leadIn);
      case Phase.free ||
          Phase.listen ||
          Phase.yourTurn ||
          Phase.oops ||
          Phase.success:
        return;
    }
  }

  void _clearSequence() {
    _sequence.clear();
    _lengths.clear();
    _beats.clear();
  }

  /// The sequence has every beat it will have: the whole song, or the
  /// longest sequence chosen.
  bool get _complete => _song != null
      ? _beats.length >= _songBeats.length
      : _sequence.length >= settings.longest;

  /// One beat more: the next of the song, both its notes if it has two, or
  /// a note picked at random.
  void _addBeat() {
    if (_song == null) {
      _sequence.add(_nextNote());
      _lengths.add(4);
      _beats.add(1);
      return;
    }
    final beat = _songBeats[_beats.length];
    for (final n in beat) {
      _sequence.add(n.note);
      _lengths.add(n.length);
    }
    _beats.add(beat.length);
  }

  /// A random note of those lit, not the same as the last one, so that two
  /// tiles in a row never look like one.
  int _nextNote() {
    if (_active < 2) return 0;
    final last = _sequence.isEmpty ? null : _sequence.last;
    int note;
    do {
      note = _random.nextInt(_active);
    } while (note == last);
    return note;
  }

  void _listen(Duration lead) {
    _cancelTimers();
    _phase = Phase.listen;
    _shown = 0;
    _done = 0;
    _held.clear();
    _flashing.clear();
    _wrong = null;
    notifyListeners();
    // Notes picked at random go at an even pace; a song with its rhythm.
    var at = lead;
    var end = lead;
    for (var i = 0; i < _sequence.length; i++) {
      final step = _song == null ? noteStep : sixteenth * _lengths[i];
      final lit = _song == null ? noteLit : step * songLit;
      final note = _sequence[i];
      _after(at, () {
        _played
          ..clear()
          ..add(note);
        _shown = i + 1;
        player.note(note);
        notifyListeners();
      });
      _after(at + lit, () {
        _played.remove(note);
        notifyListeners();
      });
      end = at + lit;
      at += step;
    }
    _after(end + handOver, () {
      // No sound and no sign of its own: the colours coming back are the
      // child's turn.
      _phase = Phase.yourTurn;
      notifyListeners();
    });
  }

  /// A finger came down on slice [note].
  void press(int note) {
    if (!isActive(note)) return;
    switch (_phase) {
      case Phase.free:
        _light(note);
        player.note(note);
      case Phase.yourTurn:
        _answer(note);
      case Phase.ready ||
          Phase.listen ||
          Phase.oops ||
          Phase.again ||
          Phase.success:
        // Not the child's turn: no sound, no light, nothing kept for later.
        return;
    }
  }

  /// A finger left slice [note].
  void release(int note) {
    final count = _held[note];
    if (count == null) return;
    if (count > 1) {
      _held[note] = count - 1;
    } else {
      _held.remove(note);
    }
    notifyListeners();
  }

  /// Lights [note] while it is held, and for a moment at least.
  void _light(int note) {
    _held[note] = (_held[note] ?? 0) + 1;
    final flash = (_flashing[note] ?? 0) + 1;
    _flashing[note] = flash;
    notifyListeners();
    _after(touchLit, () {
      if (_flashing[note] != flash) return;
      _flashing.remove(note);
      notifyListeners();
    });
  }

  void _answer(int note) {
    if (note != _sequence[_done]) {
      _mistake(note);
      return;
    }
    _light(note);
    player.note(note);
    _done++;
    if (_done < _sequence.length) {
      notifyListeners();
      return;
    }
    // Right to the end: the circle is empty again at once, with no reward
    // in between; the celebration is kept for the end of the game.
    if (_complete) {
      _success();
    } else {
      _addBeat();
      _listen(betweenRounds);
      // The note just touched still shows under the finger.
      _light(note);
    }
  }

  void _mistake(int note) {
    // Silent: the wrong note makes no sound, the tile is crossed out and
    // the circle empties.
    _cancelTimers();
    _phase = Phase.oops;
    _held.clear();
    _flashing.clear();
    _wrong = note;
    notifyListeners();
    _after(lockout, () {
      _phase = Phase.again;
      notifyListeners();
    });
  }

  void _success() {
    _cancelTimers();
    _phase = Phase.success;
    _held.clear();
    _flashing.clear();
    // Silent: every note lit at once and the star in the middle. Notes
    // sound only for the sequence and under the child's fingers.
    _played
      ..clear()
      ..addAll([for (var i = 0; i < _active; i++) i]);
    notifyListeners();
    _after(successHold, () {
      _played.clear();
      _clearSequence();
      _shown = 0;
      _done = 0;
      _phase = Phase.ready;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    settings.removeListener(_settingsChanged);
    _cancelTimers();
    super.dispose();
  }
}
