import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Rainbow Round'**
  String get appTitle;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Screen-reader label of the gear, which opens only when held, so that a child does not open it by chance.
  ///
  /// In en, this message translates to:
  /// **'Settings, hold to open'**
  String get settingsHold;

  /// No description provided for @game.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get game;

  /// No description provided for @gameMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get gameMode;

  /// No description provided for @gameSequence.
  ///
  /// In en, this message translates to:
  /// **'Listen and repeat'**
  String get gameSequence;

  /// No description provided for @gameFree.
  ///
  /// In en, this message translates to:
  /// **'Free play'**
  String get gameFree;

  /// No description provided for @labels.
  ///
  /// In en, this message translates to:
  /// **'Note names'**
  String get labels;

  /// No description provided for @labelsNone.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get labelsNone;

  /// No description provided for @labelsSolfege.
  ///
  /// In en, this message translates to:
  /// **'Do Re Mi'**
  String get labelsSolfege;

  /// No description provided for @labelsLetters.
  ///
  /// In en, this message translates to:
  /// **'C D E'**
  String get labelsLetters;

  /// No description provided for @activeSlices.
  ///
  /// In en, this message translates to:
  /// **'Notes on'**
  String get activeSlices;

  /// No description provided for @activeSlicesHint.
  ///
  /// In en, this message translates to:
  /// **'From the C up; the others stay off and silent.'**
  String get activeSlicesHint;

  /// No description provided for @startLength.
  ///
  /// In en, this message translates to:
  /// **'First sequence'**
  String get startLength;

  /// No description provided for @longest.
  ///
  /// In en, this message translates to:
  /// **'Longest sequence'**
  String get longest;

  /// No description provided for @longestHint.
  ///
  /// In en, this message translates to:
  /// **'Once it is repeated, the game is celebrated and ends.'**
  String get longestHint;

  /// No description provided for @song.
  ///
  /// In en, this message translates to:
  /// **'Song'**
  String get song;

  /// No description provided for @songHint.
  ///
  /// In en, this message translates to:
  /// **'A song sets its own length and lights every note.'**
  String get songHint;

  /// No description provided for @songRandom.
  ///
  /// In en, this message translates to:
  /// **'Random notes'**
  String get songRandom;

  /// No description provided for @songAlleMeineEntchen.
  ///
  /// In en, this message translates to:
  /// **'Alle meine Entchen'**
  String get songAlleMeineEntchen;

  /// No description provided for @songFraMartino.
  ///
  /// In en, this message translates to:
  /// **'Frère Jacques'**
  String get songFraMartino;

  /// No description provided for @songAuClairDeLaLune.
  ///
  /// In en, this message translates to:
  /// **'Au clair de la lune'**
  String get songAuClairDeLaLune;

  /// No description provided for @songRowYourBoat.
  ///
  /// In en, this message translates to:
  /// **'Row, Row, Row Your Boat'**
  String get songRowYourBoat;

  /// No description provided for @songJingleBells.
  ///
  /// In en, this message translates to:
  /// **'Jingle Bells'**
  String get songJingleBells;

  /// No description provided for @songMaryHadALittleLamb.
  ///
  /// In en, this message translates to:
  /// **'Mary Had a Little Lamb'**
  String get songMaryHadALittleLamb;

  /// No description provided for @songTwinkle.
  ///
  /// In en, this message translates to:
  /// **'Twinkle, Twinkle, Little Star'**
  String get songTwinkle;

  /// No description provided for @songOldMacDonald.
  ///
  /// In en, this message translates to:
  /// **'Old MacDonald'**
  String get songOldMacDonald;

  /// No description provided for @songHappyBirthday.
  ///
  /// In en, this message translates to:
  /// **'Happy Birthday'**
  String get songHappyBirthday;

  /// No description provided for @songOdeToJoy.
  ///
  /// In en, this message translates to:
  /// **'Ode to Joy'**
  String get songOdeToJoy;

  /// No description provided for @noteCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 note} other{{count} notes}}'**
  String noteCount(int count);

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About Rainbow Round'**
  String get about;

  /// No description provided for @aboutText.
  ///
  /// In en, this message translates to:
  /// **'A circle of seven notes to play, listen to and repeat. Free and open source, with no account, no ads and no internet.'**
  String get aboutText;

  /// No description provided for @stateReady.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get stateReady;

  /// No description provided for @stateListen.
  ///
  /// In en, this message translates to:
  /// **'Listen, do not touch'**
  String get stateListen;

  /// No description provided for @stateYourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get stateYourTurn;

  /// No description provided for @stateWait.
  ///
  /// In en, this message translates to:
  /// **'Wrong note'**
  String get stateWait;

  /// No description provided for @stateWellDone.
  ///
  /// In en, this message translates to:
  /// **'Well done'**
  String get stateWellDone;

  /// No description provided for @stateAgain.
  ///
  /// In en, this message translates to:
  /// **'Listen again'**
  String get stateAgain;

  /// No description provided for @stateFree.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get stateFree;

  /// No description provided for @sequence.
  ///
  /// In en, this message translates to:
  /// **'Sequence: {notes}'**
  String sequence(String notes);

  /// No description provided for @sequenceEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sequence yet'**
  String get sequenceEmpty;

  /// No description provided for @instrument.
  ///
  /// In en, this message translates to:
  /// **'Instrument'**
  String get instrument;

  /// No description provided for @instrumentShape.
  ///
  /// In en, this message translates to:
  /// **'Shape'**
  String get instrumentShape;

  /// No description provided for @instrumentCircle.
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get instrumentCircle;

  /// No description provided for @instrumentXylophone.
  ///
  /// In en, this message translates to:
  /// **'Xylophone'**
  String get instrumentXylophone;

  /// No description provided for @licences.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get licences;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
