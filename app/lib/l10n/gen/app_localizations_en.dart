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
  String get cancel => 'Cancel';

  @override
  String get kemGameName => 'Spy in the Team';

  @override
  String get kemGameTagline =>
      'Ask, listen, unmask the spy — or bluff your way through!';

  @override
  String get kemLocationLabel => 'Location';

  @override
  String get kemRoleLabel => 'Your role';

  @override
  String get kemHiddenLocation => '❓❓❓';

  @override
  String get kemSpyRole => 'SPY';

  @override
  String get kemSpyHint =>
      'Work out the location from the questions! You can guess anytime, but a wrong guess loses.';

  @override
  String get kemNonSpyHint =>
      'Answer without giving the location away to the spy!';

  @override
  String kemAsksPair(String asker, String target) {
    return '$asker asks $target';
  }

  @override
  String kemAsksNobody(String asker) {
    return '$asker asks';
  }

  @override
  String get kemPickTarget => 'Tap whoever they should ask!';

  @override
  String get kemCallVote => 'Vote now!';

  @override
  String get kemSpyGuessButton => 'I\'m the spy — I\'ll guess!';

  @override
  String get kemSpyGuessWarning =>
      'This reveals you to the whole group. A wrong location loses. Sure?';

  @override
  String get kemWhoAreYou => 'Who are you?';

  @override
  String get kemPickLocation => 'Which location is it?';

  @override
  String get kemVoteTitle => 'Who do you think the spy is?';

  @override
  String kemSpyWas(String name) {
    return 'The spy was $name';
  }

  @override
  String kemLocationWas(String name) {
    return 'The location was $name';
  }

  @override
  String get kemSpyWon => 'The spy wins! 🕵️';

  @override
  String get kemSpyCaught => 'The spy got caught! 🎉';

  @override
  String get hullamGameName => 'Wavelength';

  @override
  String get hullamGameTagline =>
      'One scale, one clue — are you on the same wavelength?';

  @override
  String hullamRound(int round) {
    return 'Round $round';
  }

  @override
  String get hullamPsychicTitle => 'You are the psychic!';

  @override
  String get hullamPsychicInstruction =>
      'The colored needle marks the secret target. Say a clue OUT LOUD that leads your team there!';

  @override
  String get hullamClueDone => 'Done, I said it!';

  @override
  String get hullamGuessTitle => 'Where is the target?';

  @override
  String hullamGuessInstruction(String name) {
    return 'Turn the dial based on $name\'s clue, then lock it in!';
  }

  @override
  String get hullamLock => 'Lock it in!';

  @override
  String hullamPoints(int points) {
    return '+$points points';
  }

  @override
  String get hullamNoPoints => 'Missed! 0 points';

  @override
  String get hullamNextRound => 'Next round';

  @override
  String hullamTeamScores(int a, int b) {
    return 'Team A: $a · Team B: $b';
  }

  @override
  String hullamCoopScore(int score) {
    return 'Shared score: $score';
  }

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
