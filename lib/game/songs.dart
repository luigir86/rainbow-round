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
/// both notes are heard and added at once, and each has half a tile.
enum Song {
  alleMeineEntchen('C4 D4 E4 F4 G8 G8 A4 A4 A4 A4 G16'),
  fraMartino('C4 D4 E4 C4 C4 D4 E4 C4 E4 F4 G8'),
  auClairDeLaLune('C4 C4 C4 D4 E8 D8 C4 E4 D4 D4 C16'),
  // In 6/8: a beat is three eighths.
  rowYourBoat('C6 C6 C4+D2 E6 E4+D2 E4+F2 G12'),
  jingleBells('E4 E4 E8 E4 E4 E8 E4 G4 C6+D2 E16'),
  maryHadALittleLamb('E4 D4 C4 D4 E4 E4 E8 D4 D4 D8 E4 G4 G8'),
  twinkle('C4 C4 G4 G4 A4 A4 G8 F4 F4 E4 E4 D4 D4 C8'),
  oldMacDonald('C4 C4 C4 G4 A4 A4 G8 E4 E4 D4 D4 C16'),
  // In 3/4, from the "happy" before the first bar.
  happyBirthday('C3+C1 D4 C4 F4 E8 C3+C1 D4 C4 G4 F8'),
  odeToJoy('E4 E4 F4 G4 G4 F4 E4 D4 C4 C4 D4 E4 D6+C2 C8');

  const Song(this.score);

  /// The tune, written by beat: a note is its letter and its length in
  /// sixteenths; two notes in one beat are joined by a +.
  final String score;

  /// The beats, each with one note or two.
  List<List<SongNote>> get beats => [
    for (final beat in score.split(' '))
      [
        for (final n in beat.split('+'))
          SongNote(_letters.indexOf(n[0]), int.parse(n.substring(1))),
      ],
  ];

  static const _letters = 'CDEFGAB';
}
