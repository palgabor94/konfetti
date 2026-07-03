import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:konfetti_shared/konfetti_shared.dart';

import 'l10n/l10n.dart';
import 'router.dart';
import 'theme/tokens.dart';

void main() {
  runApp(const ProviderScope(child: KonfettiApp()));
}

class KonfettiApp extends ConsumerWidget {
  const KonfettiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: AppConfig.appName,
      theme: konfettiDarkTheme(),
      routerConfig: ref.watch(routerProvider),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('hu'),
    );
  }
}
