// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Rainbow Round';

  @override
  String get settings => 'Impostazioni';

  @override
  String get settingsHold => 'Impostazioni, tieni premuto per aprire';

  @override
  String get game => 'Gioco';

  @override
  String get gameMode => 'Modalità';

  @override
  String get gameSequence => 'Ascolta e ripeti';

  @override
  String get gameFree => 'Gioco libero';

  @override
  String get labels => 'Nomi delle note';

  @override
  String get labelsNone => 'Colori';

  @override
  String get labelsSolfege => 'Do Re Mi';

  @override
  String get labelsLetters => 'C D E';

  @override
  String get activeSlices => 'Note accese';

  @override
  String get activeSlicesHint =>
      'Dal do in su; le altre restano spente e mute.';

  @override
  String get startLength => 'Prima sequenza';

  @override
  String get longest => 'Sequenza più lunga';

  @override
  String get longestHint =>
      'Quando il bambino la ripete, si festeggia e il gioco finisce.';

  @override
  String get song => 'Brano';

  @override
  String get songHint =>
      'Il brano decide la sua lunghezza e accende tutte le note.';

  @override
  String get songRandom => 'Note a caso';

  @override
  String get songAlleMeineEntchen => 'Alle meine Entchen';

  @override
  String get songFraMartino => 'Fra Martino';

  @override
  String get songAuClairDeLaLune => 'Au clair de la lune';

  @override
  String get songRowYourBoat => 'Row, Row, Row Your Boat';

  @override
  String get songJingleBells => 'Jingle Bells';

  @override
  String get songMaryHadALittleLamb => 'Mary Had a Little Lamb';

  @override
  String get songTwinkle => 'Brilla brilla la stellina';

  @override
  String get songOldMacDonald => 'Nella vecchia fattoria';

  @override
  String get songHappyBirthday => 'Tanti auguri';

  @override
  String get songOdeToJoy => 'Inno alla gioia';

  @override
  String noteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count note',
      one: '1 nota',
    );
    return '$_temp0';
  }

  @override
  String get about => 'Informazioni su Rainbow Round';

  @override
  String get aboutText =>
      'Un cerchio di sette note da suonare, ascoltare e ripetere. Gratuito e open source, senza account, senza pubblicità e senza internet.';

  @override
  String get stateReady => 'Ascolta';

  @override
  String get stateListen => 'Ascolta, non toccare';

  @override
  String get stateYourTurn => 'Tocca a te';

  @override
  String get stateWait => 'Nota sbagliata';

  @override
  String get stateWellDone => 'Ottimo!';

  @override
  String get stateAgain => 'Ascolta di nuovo';

  @override
  String get stateFree => 'Suona';

  @override
  String sequence(String notes) {
    return 'Sequenza: $notes';
  }

  @override
  String get sequenceEmpty => 'Ancora nessuna sequenza';

  @override
  String get instrument => 'Strumento';

  @override
  String get instrumentShape => 'Forma';

  @override
  String get instrumentCircle => 'Cerchio';

  @override
  String get instrumentXylophone => 'Xilofono';

  @override
  String get licences => 'Licenze';

  @override
  String get close => 'Chiudi';
}
