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
  String get cancel => 'Mégse';

  @override
  String get kemGameName => 'Kém a csapatban';

  @override
  String get kemGameTagline =>
      'Kérdezz, figyelj, leplezd le a kémet — vagy blöffölj végig!';

  @override
  String get kemLocationLabel => 'Helyszín';

  @override
  String get kemRoleLabel => 'Szereped';

  @override
  String get kemHiddenLocation => '❓❓❓';

  @override
  String get kemSpyRole => 'KÉM';

  @override
  String get kemSpyHint =>
      'Találd ki a helyszínt a kérdésekből! Bármikor tippelhetsz, de ha tévedsz, veszítesz.';

  @override
  String get kemNonSpyHint =>
      'Válaszolj úgy, hogy a kém ne jöjjön rá a helyszínre!';

  @override
  String kemAsksPair(String asker, String target) {
    return '$asker kérdez: $target';
  }

  @override
  String kemAsksNobody(String asker) {
    return '$asker kérdez';
  }

  @override
  String get kemPickTarget => 'Koppints arra, akit kérdez!';

  @override
  String get kemCallVote => 'Szavazás!';

  @override
  String get kemSpyGuessButton => 'A kém vagyok — tippelek!';

  @override
  String get kemSpyGuessWarning =>
      'Ezzel felfeded magad az egész csapat előtt. Ha rossz helyszínt mondasz, veszítesz. Biztos?';

  @override
  String get kemWhoAreYou => 'Ki vagy?';

  @override
  String get kemPickLocation => 'Melyik a helyszín?';

  @override
  String get kemVoteTitle => 'Szerinted ki a kém?';

  @override
  String kemSpyWas(String name) {
    return 'A kém: $name';
  }

  @override
  String kemLocationWas(String name) {
    return 'A helyszín: $name';
  }

  @override
  String get kemSpyWon => 'A kém nyert! 🕵️';

  @override
  String get kemSpyCaught => 'Lebukott a kém! 🎉';

  @override
  String get hullamGameName => 'Hullámhossz';

  @override
  String get hullamGameTagline =>
      'Egy skála, egy támpont — egy hullámhosszon vagytok?';

  @override
  String hullamRound(int round) {
    return '$round. kör';
  }

  @override
  String get hullamPsychicTitle => 'Te vagy a médium!';

  @override
  String get hullamPsychicInstruction =>
      'A színes tű a titkos célon áll. Mondj HANGOSAN egy támpontot, ami odavezeti a csapatod!';

  @override
  String get hullamClueDone => 'Megvan, mondtam!';

  @override
  String get hullamGuessTitle => 'Hol a cél a skálán?';

  @override
  String hullamGuessInstruction(String name) {
    return '$name támpontja alapján tekerjétek a tűt, aztán rögzítsétek!';
  }

  @override
  String get hullamLock => 'Rögzítjük!';

  @override
  String hullamPoints(int points) {
    return '+$points pont';
  }

  @override
  String get hullamNoPoints => 'Mellément! 0 pont';

  @override
  String get hullamNextRound => 'Következő kör';

  @override
  String hullamTeamScores(int a, int b) {
    return 'A csapat: $a · B csapat: $b';
  }

  @override
  String hullamCoopScore(int score) {
    return 'Közös pontszám: $score';
  }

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
