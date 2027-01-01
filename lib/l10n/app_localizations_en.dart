// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Rainbow Round';

  @override
  String get settings => 'Settings';

  @override
  String get settingsHold => 'Settings, hold to open';

  @override
  String get game => 'Game';

  @override
  String get gameMode => 'Mode';

  @override
  String get gameSequence => 'Listen and repeat';

  @override
  String get gameFree => 'Free play';

  @override
  String get labels => 'Note names';

  @override
  String get labelsNone => 'Colours';

  @override
  String get labelsSolfege => 'Do Re Mi';

  @override
  String get labelsLetters => 'C D E';

  @override
  String get activeSlices => 'Notes on';

  @override
  String get activeSlicesHint =>
      'From the C up; the others stay off and silent.';

  @override
  String get startLength => 'First sequence';

  @override
  String get longest => 'Longest sequence';

  @override
  String get longestHint =>
      'Once it is repeated, the game is celebrated and ends.';

  @override
  String get song => 'Song';

  @override
  String get songHint => 'A song sets its own length and lights every note.';

  @override
  String get songRandom => 'Random notes';

  @override
  String get songAlleMeineEntchen => 'Alle meine Entchen';

  @override
  String get songFraMartino => 'Frère Jacques';

  @override
  String get songAuClairDeLaLune => 'Au clair de la lune';

  @override
  String get songRowYourBoat => 'Row, Row, Row Your Boat';

  @override
  String get songJingleBells => 'Jingle Bells';

  @override
  String get songMaryHadALittleLamb => 'Mary Had a Little Lamb';

  @override
  String get songTwinkle => 'Twinkle, Twinkle, Little Star';

  @override
  String get songOldMacDonald => 'Old MacDonald';

  @override
  String get songHappyBirthday => 'Happy Birthday';

  @override
  String get songOdeToJoy => 'Ode to Joy';

  @override
  String noteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count notes',
      one: '1 note',
    );
    return '$_temp0';
  }

  @override
  String get about => 'About Rainbow Round';

  @override
  String get aboutText =>
      'A circle of seven notes to play, listen to and repeat. Free and open source, with no account, no ads and no internet.';

  @override
  String get stateReady => 'Listen';

  @override
  String get stateListen => 'Listen, do not touch';

  @override
  String get stateYourTurn => 'Your turn';

  @override
  String get stateWait => 'Wrong note';

  @override
  String get stateWellDone => 'Well done';

  @override
  String get stateAgain => 'Listen again';

  @override
  String get stateFree => 'Play';

  @override
  String sequence(String notes) {
    return 'Sequence: $notes';
  }

  @override
  String get sequenceEmpty => 'No sequence yet';

  @override
  String get instrument => 'Instrument';

  @override
  String get instrumentShape => 'Shape';

  @override
  String get instrumentCircle => 'Circle';

  @override
  String get instrumentXylophone => 'Xylophone';

  @override
  String get licences => 'Licences';

  @override
  String get close => 'Close';
}
