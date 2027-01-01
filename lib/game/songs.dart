/// A note of a song: which slice, and how long it lasts.
class SongNote {
  const SongNote(this.note, this.length);

  /// The slice, 0 the C to 6 the B.
  final int note;

  /// How long it lasts, in sixteenths: 4 is a quarter note.
  final int length;
}

/// The songs the circle can play instead of notes picked at random: real
/// tunes, in the public domain, on the seven notes of the circle alone
/// (no sharps, no high C), only their first phrase.
///
/// A song grows one beat at a time. A beat with two notes in it (two
/// eighths, or a dotted note and the short one after it) comes in whole:
/// both notes are heard and added at once.
enum Song {
  alleMeineEntchen(4, 4, 'C4 D4 E4 F4 | G8 G8 | A4 A4 A4 A4 | G16'),
  fraMartino(4, 4, 'C4 D4 E4 C4 | C4 D4 E4 C4 | E4 F4 G8'),
  auClairDeLaLune(4, 4, 'C4 C4 C4 D4 | E8 D8 | C4 E4 D4 D4 | C16'),
  rowYourBoat(6, 8, 'C6 C6 | C4+D2 E6 | E4+D2 E4+F2 | G12'),
  jingleBells(4, 4, 'E4 E4 E8 | E4 E4 E8 | E4 G4 C6+D2 | E16'),
  maryHadALittleLamb(4, 4, 'E4 D4 C4 D4 | E4 E4 E8 | D4 D4 D8 | E4 G4 G8'),
  twinkle(4, 4, 'C4 C4 G4 G4 | A4 A4 G8 | F4 F4 E4 E4 | D4 D4 C8'),
  oldMacDonald(4, 4, 'C4 C4 C4 G4 | A4 A4 G8 | E4 E4 D4 D4 | C16'),
  // From the "happy" before the first bar.
  happyBirthday(3, 4, 'C3+C1 | D4 C4 F4 | E8 C3+C1 | D4 C4 G4 | F8'),
  odeToJoy(4, 4, 'E4 E4 F4 G4 | G4 F4 E4 D4 | C4 C4 D4 E4 | D6+C2 C8');

  const Song(this.beatsInBar, this.beatUnit, this.score);

  /// The time signature, as written at the start of the staff.
  final int beatsInBar;
  final int beatUnit;

  /// The tune, written by bar (|) and by beat: a note is its letter and its
  /// length in sixteenths; two notes in one beat are joined by a +.
  final String score;

  /// The bars, each a list of beats, each with one note or two.
  List<List<List<SongNote>>> get bars => [
    for (final bar in score.split('|'))
      [
        for (final beat in bar.trim().split(' '))
          [
            for (final n in beat.split('+'))
              SongNote(_letters.indexOf(n[0]), int.parse(n.substring(1))),
          ],
      ],
  ];

  /// The beats, in order, each with one note or two.
  List<List<SongNote>> get beats => [for (final bar in bars) ...bar];

  /// The notes, in order.
  List<SongNote> get notes => [for (final beat in beats) ...beat];

  static const _letters = 'CDEFGAB';
}
