import 'package:konfetti_shared/konfetti_shared.dart';
import 'package:test/test.dart';

void main() {
  final players = [
    const PlayerInfo(id: 'a', name: 'Anna', avatar: '🦊', isHost: true),
    const PlayerInfo(id: 'b', name: 'Bence', avatar: '🐙', isHost: false),
  ];

  PassAndPlaySession session() => PassAndPlaySession(
        game: const DemoGame(),
        players: players,
        seed: 42,
      );

  test('exposes LOCAL room, host mode and a connected stream', () async {
    final s = session();
    expect(s.roomCode, AppConfig.localRoomCode);
    expect(s.isHost, isTrue);
    expect(await s.connection.first, SessionConnection.connected);
    expect(await s.players.first, players);
    await s.leave();
  });

  test('publicState replays the latest snapshot to late listeners', () async {
    final s = session();
    await s.start();
    expect((await s.publicState.first)['phase'], DemoLogic.phaseReveal);
    await s.leave();
  });

  test('submit before start throws', () {
    final s = session();
    expect(() => s.submit(DemoLogic.actionAckReveal, {}), throwsStateError);
  });

  test('privateState follows the active player', () async {
    final s = session();
    await s.start();

    s.setActivePlayer('a');
    final emojiA = (await s.privateState.first)['secretEmoji'];
    s.setActivePlayer('b');
    final emojiB = (await s.privateState.first)['secretEmoji'];

    expect(emojiA, s.privateFor('a')['secretEmoji']);
    expect(emojiB, s.privateFor('b')['secretEmoji']);
    await s.leave();
  });

  test('submit acts as the active player', () async {
    final s = session();
    await s.start();

    s.setActivePlayer('b');
    await s.submit(DemoLogic.actionAckReveal, {});

    final revealed = s.publicSnapshot['revealed'] as Map<dynamic, dynamic>;
    expect(revealed['b'], isTrue);
    expect(revealed['a'], isFalse);
    await s.leave();
  });

  test('a full pass-and-play game reaches results through the session',
      () async {
    final s = session();
    await s.start();

    final order =
        (s.publicSnapshot['playerOrder'] as List<dynamic>).cast<String>();
    for (final pid in order) {
      s.setActivePlayer(pid);
      await s.submit(DemoLogic.actionAckReveal, {});
    }
    for (final (i, pid) in order.indexed) {
      s.setActivePlayer(pid);
      await s.submit(DemoLogic.actionSubmitTaps, {'count': 10 + i});
    }

    expect(s.publicSnapshot['phase'], DemoLogic.phaseResults);
    final results = s.publicSnapshot['results'] as Map<dynamic, dynamic>;
    expect(results['winnerIds'], [order.last]);
    await s.leave();
  });

  test('rematch resets state but keeps players', () async {
    final s = session();
    await s.start();
    s.setActivePlayer('a');
    await s.submit(DemoLogic.actionAckReveal, {});

    await s.rematch();
    final revealed = s.publicSnapshot['revealed'] as Map<dynamic, dynamic>;
    expect(revealed.values, everyElement(isFalse));
    expect(await s.players.first, players);
    await s.leave();
  });
}
