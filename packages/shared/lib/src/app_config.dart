/// Product-wide constants. The brand string must never be hardcoded in UI or
/// data — always reference [AppConfig.appName].
abstract final class AppConfig {
  static const String appName = 'Konfetti';

  /// Overall group size limits enforced by the shell; individual games may
  /// narrow this range via [PartyGame.minPlayers]/[PartyGame.maxPlayers].
  static const int minPlayers = 2;
  static const int maxPlayers = 8;

  /// Room code used by [PassAndPlaySession].
  static const String localRoomCode = 'LOCAL';
}
