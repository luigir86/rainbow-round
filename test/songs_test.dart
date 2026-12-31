import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rainbow_round/app/settings.dart';
import 'package:rainbow_round/audio/note_player.dart';
import 'package:rainbow_round/game/game_controller.dart';
import 'package:rainbow_round/game/notes.dart';
import 'package:rainbow_round/game/songs.dart';

void main() {
  group('every song', () {
    for (final song in Song.values) {
      test('${song.name} is on the seven notes, a beat at a time', () {
        final beats = song.beats;
        expect(beats, isNotEmpty);
        for (final beat in beats) {
          expect(beat.length, inInclusiveRange(1, 2));
          for (final n in beat) {
            expect(n.note, inInclusiveRange(0, Notes.count - 1));
            expect(n.length, greaterThan(0));
          }
        }
        // Three lines of five tiles at most.
        expect(beats.length, lessThanOrEqualTo(15));
      });
    }
  });

  group('a song in the game', () {
    late SilentNotePlayer player;
    late AppSettings settings;
    late GameController game;

    setUp(() {
      player = SilentNotePlayer();
      settings = AppSettings()
        ..activeCount = 3
        ..song = Song.happyBirthday;
      game = GameController(player: player, settings: settings);
    });

    tearDown(() => game.dispose());

    void repeat() {
      for (final n in game.sequence) {
        game.press(n);
        game.release(n);
      }
    }

    test('lights every note, whatever was chosen for random notes', () {
      expect(game.activeCount, Notes.count);
    });

    test('grows a beat at a time: two notes in one beat come in together', () {
      fakeAsync((async) {
        game.touchMiddle();
        // TANTI AUGURI starts with the two notes of "tanti" in one beat.
        expect(game.beats, [2, 1]);
        expect(game.sequence, [0, 0, 1]);
        async.elapse(const Duration(seconds: 10));
        expect(game.phase, Phase.yourTurn);
        repeat();
        expect(game.beats, [2, 1, 1]);
        expect(game.sequence, [0, 0, 1, 0]);
      });
    });

    test('plays its rhythm, and ends with the celebration at its end', () {
      fakeAsync((async) {
        game.touchMiddle();
        async.elapse(GameController.leadIn);
        expect(player.played, [0]);
        // The dotted eighth, then the sixteenth after it.
        async.elapse(GameController.sixteenth * 3);
        expect(player.played, [0, 0]);
        async.elapse(GameController.sixteenth);
        expect(player.played, [0, 0, 1]);
        final beats = Song.happyBirthday.beats.length;
        expect(game.longestBeats, beats);
        for (var round = 0; round < beats - 1; round++) {
          async.elapse(const Duration(seconds: 20));
          expect(game.phase, Phase.yourTurn);
          repeat();
        }
        expect(game.phase, Phase.success);
      });
    });

    test('a mistake hears the same beats again', () {
      fakeAsync((async) {
        game.touchMiddle();
        async.elapse(const Duration(seconds: 10));
        game.press(5);
        expect(game.phase, Phase.oops);
        async.elapse(GameController.lockout);
        game.touchMiddle();
        expect(game.beats, [2, 1]);
      });
    });
  });
}
