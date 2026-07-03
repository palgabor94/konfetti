import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:konfetti_shared/konfetti_shared.dart';

import '../l10n/l10n.dart';
import 'demo/demo_screen.dart';
import 'hullam/hullam_screen.dart';
import 'kem/kem_screen.dart';

/// App-side binding of a [PartyGame] to its UI and store metadata. The shell
/// only ever iterates this registry; nothing else knows concrete games.
class GameModule {
  const GameModule({
    required this.game,
    required this.nameOf,
    required this.taglineOf,
    required this.emoji,
    required this.buildScreen,
    this.buildResultsHeader,
    this.hasContentPack = false,
    this.debugOnly = false,
  });

  final PartyGame game;
  final String Function(AppLocalizations) nameOf;
  final String Function(AppLocalizations) taglineOf;
  final String emoji;
  final WidgetBuilder buildScreen;

  /// Optional game-flavored block rendered above the shared scoreboard
  /// (e.g. kem: who the spy was, which location).
  final WidgetBuilder? buildResultsHeader;

  /// True if a JSON pack must be loaded from the shared package before
  /// GameLogic.setup runs.
  final bool hasContentPack;

  /// Dev fixtures (demo game) never show up in release builds.
  final bool debugOnly;

  String get id => game.id;
}

final List<GameModule> gameRegistry = [
  GameModule(
    game: const KemGame(),
    nameOf: (l) => l.kemGameName,
    taglineOf: (l) => l.kemGameTagline,
    emoji: '🕵️',
    hasContentPack: true,
    buildScreen: (context) => const KemGameScreen(),
    buildResultsHeader: (context) => const KemResultsHeader(),
  ),
  GameModule(
    game: const HullamGame(),
    nameOf: (l) => l.hullamGameName,
    taglineOf: (l) => l.hullamGameTagline,
    emoji: '🎯',
    hasContentPack: true,
    buildScreen: (context) => const HullamGameScreen(),
    buildResultsHeader: (context) => const HullamResultsHeader(),
  ),
  GameModule(
    game: const DemoGame(),
    nameOf: (l) => l.demoGameName,
    taglineOf: (l) => l.demoGameTagline,
    emoji: '⚡️',
    debugOnly: true,
    buildScreen: (context) => const DemoGameScreen(),
  ),
];

final visibleGamesProvider = Provider<List<GameModule>>(
  (ref) => [
    for (final m in gameRegistry)
      if (!m.debugOnly || kDebugMode) m,
  ],
);

GameModule? moduleById(String gameId) {
  for (final m in gameRegistry) {
    if (m.id == gameId) return m;
  }
  return null;
}
