import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:konfetti_shared/konfetti_shared.dart';

import '../../games/content_loader.dart';
import '../../games/registry.dart';
import '../../l10n/l10n.dart';
import '../../session/providers.dart';
import '../../theme/tokens.dart';

const _avatarPool = ['🦊', '🐙', '🦄', '🐸', '🦁', '🐼', '🦉', '🐳'];

/// Pass-and-play roster: add 2–8 names on the host phone, then start.
/// (Multi-device lobby with QR join lands in M2 as a separate screen.)
class PlayerSetupScreen extends ConsumerStatefulWidget {
  const PlayerSetupScreen({super.key, required this.module});

  final GameModule module;

  @override
  ConsumerState<PlayerSetupScreen> createState() => _PlayerSetupScreenState();
}

class _PlayerSetupScreenState extends ConsumerState<PlayerSetupScreen> {
  final _names = <String>[];
  final _controller = TextEditingController();
  bool _starting = false;

  int get _minPlayers =>
      max(widget.module.game.minPlayers, AppConfig.minPlayers);
  int get _maxPlayers =>
      min(widget.module.game.maxPlayers, AppConfig.maxPlayers);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addPlayer() {
    final name = _controller.text.trim();
    if (name.isEmpty || _names.length >= _maxPlayers) return;
    setState(() {
      _names.add(name);
      _controller.clear();
    });
  }

  Future<void> _start() async {
    if (_starting) return;
    setState(() => _starting = true);
    final locale = Localizations.localeOf(context).languageCode;
    final players = [
      for (final (i, name) in _names.indexed)
        PlayerInfo(
          id: 'p$i',
          name: name,
          avatar: _avatarPool[i % _avatarPool.length],
          isHost: i == 0,
        ),
    ];
    final content = widget.module.hasContentPack
        ? await loadContentPack(widget.module.id, locale: locale)
        : const <String, dynamic>{};
    await ref.read(activeGameProvider.notifier).startPassAndPlay(
          module: widget.module,
          players: players,
          content: content,
        );
    if (mounted) context.go('/play');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ramp = KonfettiTokens.rampFor(widget.module.id);
    final canStart = _names.length >= _minPlayers && !_starting;

    return Scaffold(
      appBar: AppBar(title: Text(widget.module.nameOf(l10n))),
      body: Padding(
        padding: KonfettiTokens.screenPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${l10n.playersTitle} · ${l10n.playersCount(_names.length, _maxPlayers)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    maxLength: 16,
                    decoration: InputDecoration(
                      hintText: l10n.playerNameHint,
                      counterText: '',
                      filled: true,
                      fillColor: KonfettiTokens.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                            KonfettiTokens.radiusButton),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _addPlayer(),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton.filled(
                  onPressed:
                      _names.length < _maxPlayers ? _addPlayer : null,
                  style: IconButton.styleFrom(
                    backgroundColor: ramp.primary,
                    foregroundColor: ramp.onPrimary,
                  ),
                  tooltip: l10n.addPlayer,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: [
                  for (final (i, name) in _names.indexed)
                    Card(
                      child: ListTile(
                        leading: Text(
                          _avatarPool[i % _avatarPool.length],
                          style: const TextStyle(fontSize: 24),
                        ),
                        title: Text(name),
                        trailing: IconButton(
                          icon: const Icon(Icons.close,
                              color: KonfettiTokens.textSecondary),
                          onPressed: () =>
                              setState(() => _names.removeAt(i)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (!canStart && !_starting)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l10n.needMorePlayers(_minPlayers),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: KonfettiTokens.textSecondary),
                ),
              ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: ramp.primary,
                foregroundColor: ramp.onPrimary,
              ),
              onPressed: canStart ? _start : null,
              child: Text(l10n.startGame),
            ),
          ],
        ),
      ),
    );
  }
}
