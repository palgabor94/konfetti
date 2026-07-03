import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hu.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hu'),
  ];

  /// No description provided for @gamesTitle.
  ///
  /// In hu, this message translates to:
  /// **'Játékok'**
  String get gamesTitle;

  /// No description provided for @gameMeta.
  ///
  /// In hu, this message translates to:
  /// **'{minPlayers}–{maxPlayers} fő · kb. {minutes} perc'**
  String gameMeta(int minPlayers, int maxPlayers, int minutes);

  /// No description provided for @playersTitle.
  ///
  /// In hu, this message translates to:
  /// **'Játékosok'**
  String get playersTitle;

  /// No description provided for @playerNameHint.
  ///
  /// In hu, this message translates to:
  /// **'Játékos neve'**
  String get playerNameHint;

  /// No description provided for @addPlayer.
  ///
  /// In hu, this message translates to:
  /// **'Hozzáadás'**
  String get addPlayer;

  /// No description provided for @startGame.
  ///
  /// In hu, this message translates to:
  /// **'Indítás'**
  String get startGame;

  /// No description provided for @needMorePlayers.
  ///
  /// In hu, this message translates to:
  /// **'Legalább {min} játékos kell'**
  String needMorePlayers(int min);

  /// No description provided for @playersCount.
  ///
  /// In hu, this message translates to:
  /// **'{count} / {max} játékos'**
  String playersCount(int count, int max);

  /// No description provided for @passPhoneTo.
  ///
  /// In hu, this message translates to:
  /// **'Add át a telefont: {name}'**
  String passPhoneTo(String name);

  /// No description provided for @revealButton.
  ///
  /// In hu, this message translates to:
  /// **'Itt vagyok, mutasd!'**
  String get revealButton;

  /// No description provided for @gotIt.
  ///
  /// In hu, this message translates to:
  /// **'Megvan!'**
  String get gotIt;

  /// No description provided for @turnOf.
  ///
  /// In hu, this message translates to:
  /// **'{name} köre'**
  String turnOf(String name);

  /// No description provided for @secondsShort.
  ///
  /// In hu, this message translates to:
  /// **'{seconds} mp'**
  String secondsShort(int seconds);

  /// No description provided for @resultsTitle.
  ///
  /// In hu, this message translates to:
  /// **'Eredmény'**
  String get resultsTitle;

  /// No description provided for @winnerLabel.
  ///
  /// In hu, this message translates to:
  /// **'Győztes: {names}'**
  String winnerLabel(String names);

  /// No description provided for @playAgain.
  ///
  /// In hu, this message translates to:
  /// **'Új kör'**
  String get playAgain;

  /// No description provided for @backToGames.
  ///
  /// In hu, this message translates to:
  /// **'Vissza a játékokhoz'**
  String get backToGames;

  /// No description provided for @cancel.
  ///
  /// In hu, this message translates to:
  /// **'Mégse'**
  String get cancel;

  /// No description provided for @kemGameName.
  ///
  /// In hu, this message translates to:
  /// **'Kém a csapatban'**
  String get kemGameName;

  /// No description provided for @kemGameTagline.
  ///
  /// In hu, this message translates to:
  /// **'Kérdezz, figyelj, leplezd le a kémet — vagy blöffölj végig!'**
  String get kemGameTagline;

  /// No description provided for @kemLocationLabel.
  ///
  /// In hu, this message translates to:
  /// **'Helyszín'**
  String get kemLocationLabel;

  /// No description provided for @kemRoleLabel.
  ///
  /// In hu, this message translates to:
  /// **'Szereped'**
  String get kemRoleLabel;

  /// No description provided for @kemHiddenLocation.
  ///
  /// In hu, this message translates to:
  /// **'❓❓❓'**
  String get kemHiddenLocation;

  /// No description provided for @kemSpyRole.
  ///
  /// In hu, this message translates to:
  /// **'KÉM'**
  String get kemSpyRole;

  /// No description provided for @kemSpyHint.
  ///
  /// In hu, this message translates to:
  /// **'Találd ki a helyszínt a kérdésekből! Bármikor tippelhetsz, de ha tévedsz, veszítesz.'**
  String get kemSpyHint;

  /// No description provided for @kemNonSpyHint.
  ///
  /// In hu, this message translates to:
  /// **'Válaszolj úgy, hogy a kém ne jöjjön rá a helyszínre!'**
  String get kemNonSpyHint;

  /// No description provided for @kemAsksPair.
  ///
  /// In hu, this message translates to:
  /// **'{asker} kérdez: {target}'**
  String kemAsksPair(String asker, String target);

  /// No description provided for @kemAsksNobody.
  ///
  /// In hu, this message translates to:
  /// **'{asker} kérdez'**
  String kemAsksNobody(String asker);

  /// No description provided for @kemPickTarget.
  ///
  /// In hu, this message translates to:
  /// **'Koppints arra, akit kérdez!'**
  String get kemPickTarget;

  /// No description provided for @kemCallVote.
  ///
  /// In hu, this message translates to:
  /// **'Szavazás!'**
  String get kemCallVote;

  /// No description provided for @kemSpyGuessButton.
  ///
  /// In hu, this message translates to:
  /// **'A kém vagyok — tippelek!'**
  String get kemSpyGuessButton;

  /// No description provided for @kemSpyGuessWarning.
  ///
  /// In hu, this message translates to:
  /// **'Ezzel felfeded magad az egész csapat előtt. Ha rossz helyszínt mondasz, veszítesz. Biztos?'**
  String get kemSpyGuessWarning;

  /// No description provided for @kemWhoAreYou.
  ///
  /// In hu, this message translates to:
  /// **'Ki vagy?'**
  String get kemWhoAreYou;

  /// No description provided for @kemPickLocation.
  ///
  /// In hu, this message translates to:
  /// **'Melyik a helyszín?'**
  String get kemPickLocation;

  /// No description provided for @kemVoteTitle.
  ///
  /// In hu, this message translates to:
  /// **'Szerinted ki a kém?'**
  String get kemVoteTitle;

  /// No description provided for @kemSpyWas.
  ///
  /// In hu, this message translates to:
  /// **'A kém: {name}'**
  String kemSpyWas(String name);

  /// No description provided for @kemLocationWas.
  ///
  /// In hu, this message translates to:
  /// **'A helyszín: {name}'**
  String kemLocationWas(String name);

  /// No description provided for @kemSpyWon.
  ///
  /// In hu, this message translates to:
  /// **'A kém nyert! 🕵️'**
  String get kemSpyWon;

  /// No description provided for @kemSpyCaught.
  ///
  /// In hu, this message translates to:
  /// **'Lebukott a kém! 🎉'**
  String get kemSpyCaught;

  /// No description provided for @hullamGameName.
  ///
  /// In hu, this message translates to:
  /// **'Hullámhossz'**
  String get hullamGameName;

  /// No description provided for @hullamGameTagline.
  ///
  /// In hu, this message translates to:
  /// **'Egy skála, egy támpont — egy hullámhosszon vagytok?'**
  String get hullamGameTagline;

  /// No description provided for @hullamRound.
  ///
  /// In hu, this message translates to:
  /// **'{round}. kör'**
  String hullamRound(int round);

  /// No description provided for @hullamPsychicTitle.
  ///
  /// In hu, this message translates to:
  /// **'Te vagy a médium!'**
  String get hullamPsychicTitle;

  /// No description provided for @hullamPsychicInstruction.
  ///
  /// In hu, this message translates to:
  /// **'A színes tű a titkos célon áll. Mondj HANGOSAN egy támpontot, ami odavezeti a csapatod!'**
  String get hullamPsychicInstruction;

  /// No description provided for @hullamClueDone.
  ///
  /// In hu, this message translates to:
  /// **'Megvan, mondtam!'**
  String get hullamClueDone;

  /// No description provided for @hullamGuessTitle.
  ///
  /// In hu, this message translates to:
  /// **'Hol a cél a skálán?'**
  String get hullamGuessTitle;

  /// No description provided for @hullamGuessInstruction.
  ///
  /// In hu, this message translates to:
  /// **'{name} támpontja alapján tekerjétek a tűt, aztán rögzítsétek!'**
  String hullamGuessInstruction(String name);

  /// No description provided for @hullamLock.
  ///
  /// In hu, this message translates to:
  /// **'Rögzítjük!'**
  String get hullamLock;

  /// No description provided for @hullamPoints.
  ///
  /// In hu, this message translates to:
  /// **'+{points} pont'**
  String hullamPoints(int points);

  /// No description provided for @hullamNoPoints.
  ///
  /// In hu, this message translates to:
  /// **'Mellément! 0 pont'**
  String get hullamNoPoints;

  /// No description provided for @hullamNextRound.
  ///
  /// In hu, this message translates to:
  /// **'Következő kör'**
  String get hullamNextRound;

  /// No description provided for @hullamTeamScores.
  ///
  /// In hu, this message translates to:
  /// **'A csapat: {a} · B csapat: {b}'**
  String hullamTeamScores(int a, int b);

  /// No description provided for @hullamCoopScore.
  ///
  /// In hu, this message translates to:
  /// **'Közös pontszám: {score}'**
  String hullamCoopScore(int score);

  /// No description provided for @demoGameName.
  ///
  /// In hu, this message translates to:
  /// **'Villámkör (demó)'**
  String get demoGameName;

  /// No description provided for @demoGameTagline.
  ///
  /// In hu, this message translates to:
  /// **'Fejlesztői tesztjáték: titkos kabala és tempó'**
  String get demoGameTagline;

  /// No description provided for @demoSecretTitle.
  ///
  /// In hu, this message translates to:
  /// **'A titkos kabalád'**
  String get demoSecretTitle;

  /// No description provided for @demoSecretHint.
  ///
  /// In hu, this message translates to:
  /// **'Jegyezd meg, aztán add tovább a telefont!'**
  String get demoSecretHint;

  /// No description provided for @demoGetReady.
  ///
  /// In hu, this message translates to:
  /// **'{name}, készülj!'**
  String demoGetReady(String name);

  /// No description provided for @demoTapExplainer.
  ///
  /// In hu, this message translates to:
  /// **'Ha indítod, {seconds} másodpercig nyomkodhatod a gombot. Minden nyomás egy pont!'**
  String demoTapExplainer(int seconds);

  /// No description provided for @demoStartTapping.
  ///
  /// In hu, this message translates to:
  /// **'Mehet!'**
  String get demoStartTapping;

  /// No description provided for @demoTapButton.
  ///
  /// In hu, this message translates to:
  /// **'NYOMD!'**
  String get demoTapButton;

  /// No description provided for @demoTapCount.
  ///
  /// In hu, this message translates to:
  /// **'{count} nyomás'**
  String demoTapCount(int count);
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
      <String>['en', 'hu'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hu':
      return AppLocalizationsHu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
