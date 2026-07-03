// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get gamesTitle => 'Games';

  @override
  String gameMeta(int minPlayers, int maxPlayers, int minutes) {
    return '$minPlayers–$maxPlayers players · ~$minutes min';
  }

  @override
  String get playersTitle => 'Players';

  @override
  String get playerNameHint => 'Player name';

  @override
  String get addPlayer => 'Add';

  @override
  String get startGame => 'Start';

  @override
  String needMorePlayers(int min) {
    return 'You need at least $min players';
  }

  @override
  String playersCount(int count, int max) {
    return '$count / $max players';
  }

  @override
  String passPhoneTo(String name) {
    return 'Pass the phone to $name';
  }

  @override
  String get revealButton => 'I\'m here, show me!';

  @override
  String get gotIt => 'Got it!';

  @override
  String turnOf(String name) {
    return '$name\'s turn';
  }

  @override
  String secondsShort(int seconds) {
    return '${seconds}s';
  }

  @override
  String get resultsTitle => 'Results';

  @override
  String winnerLabel(String names) {
    return 'Winner: $names';
  }

  @override
  String get playAgain => 'Play again';

  @override
  String get backToGames => 'Back to games';

  @override
  String get demoGameName => 'Lightning round (demo)';

  @override
  String get demoGameTagline => 'Dev test game: secret mascot and speed';

  @override
  String get demoSecretTitle => 'Your secret mascot';

  @override
  String get demoSecretHint => 'Memorize it, then pass the phone on!';

  @override
  String demoGetReady(String name) {
    return '$name, get ready!';
  }

  @override
  String demoTapExplainer(int seconds) {
    return 'Once you start, you have $seconds seconds to mash the button. Every tap is a point!';
  }

  @override
  String get demoStartTapping => 'Go!';

  @override
  String get demoTapButton => 'TAP!';

  @override
  String demoTapCount(int count) {
    return '$count taps';
  }
}
