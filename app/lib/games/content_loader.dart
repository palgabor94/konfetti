import 'dart:convert';

import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart';

/// Loads a versioned content pack bundled with the shared package
/// (`packages/shared/assets/content/{gameId}/{locale}.json`).
/// Falls back to `hu` — the source language always ships.
Future<Map<String, dynamic>> loadContentPack(
  String gameId, {
  String locale = 'hu',
}) async {
  String raw;
  try {
    raw = await rootBundle
        .loadString(_assetPath(gameId, locale), cache: false);
  } on FlutterError {
    raw = await rootBundle.loadString(_assetPath(gameId, 'hu'), cache: false);
  }
  return (jsonDecode(raw) as Map<dynamic, dynamic>).cast<String, dynamic>();
}

String _assetPath(String gameId, String locale) =>
    'packages/konfetti_shared/assets/content/$gameId/$locale.json';
