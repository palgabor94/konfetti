// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hungarian (`hu`).
class AppLocalizationsHu extends AppLocalizations {
  AppLocalizationsHu([String locale = 'hu']) : super(locale);

  @override
  String get gamesTitle => 'Játékok';

  @override
  String gameMeta(int minPlayers, int maxPlayers, int minutes) {
    return '$minPlayers–$maxPlayers fő · kb. $minutes perc';
  }

  @override
  String get playersTitle => 'Játékosok';

  @override
  String get playerNameHint => 'Játékos neve';

  @override
  String get addPlayer => 'Hozzáadás';

  @override
  String get startGame => 'Indítás';

  @override
  String needMorePlayers(int min) {
    return 'Legalább $min játékos kell';
  }

  @override
  String playersCount(int count, int max) {
    return '$count / $max játékos';
  }

  @override
  String passPhoneTo(String name) {
    return 'Add át a telefont: $name';
  }

  @override
  String get revealButton => 'Itt vagyok, mutasd!';

  @override
  String get gotIt => 'Megvan!';

  @override
  String turnOf(String name) {
    return '$name köre';
  }

  @override
  String secondsShort(int seconds) {
    return '$seconds mp';
  }

  @override
  String get resultsTitle => 'Eredmény';

  @override
  String winnerLabel(String names) {
    return 'Győztes: $names';
  }

  @override
  String get playAgain => 'Új kör';

  @override
  String get backToGames => 'Vissza a játékokhoz';

  @override
  String get demoGameName => 'Villámkör (demó)';

  @override
  String get demoGameTagline => 'Fejlesztői tesztjáték: titkos kabala és tempó';

  @override
  String get demoSecretTitle => 'A titkos kabalád';

  @override
  String get demoSecretHint => 'Jegyezd meg, aztán add tovább a telefont!';

  @override
  String demoGetReady(String name) {
    return '$name, készülj!';
  }

  @override
  String demoTapExplainer(int seconds) {
    return 'Ha indítod, $seconds másodpercig nyomkodhatod a gombot. Minden nyomás egy pont!';
  }

  @override
  String get demoStartTapping => 'Mehet!';

  @override
  String get demoTapButton => 'NYOMD!';

  @override
  String demoTapCount(int count) {
    return '$count nyomás';
  }
}
