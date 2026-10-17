import 'dart:convert';

import 'package:flutter/services.dart';

/// English overlay for the Thai seed text in `seed.dart`, loaded from
/// [seedOverlayAsset] (`{"<Thai seed text>": "<English>"}`).
///
/// Keyed by the exact Thai seed value, so it only replaces text that is still
/// the original fixture. Anything a user typed or edited has no entry and is
/// shown as typed. Person names intentionally stay Thai.
const seedOverlayAsset = 'assets/i18n/seed_en.json';

Map<String, String> _seedEn = const {};

Future<void> loadSeedOverlay(AssetBundle bundle) async =>
    setSeedOverlay(await bundle.loadString(seedOverlayAsset));

void setSeedOverlay(String json) =>
    _seedEn = Map<String, String>.from(jsonDecode(json) as Map);

/// [text] in [lang]: the English overlay when one exists, otherwise as-is.
String? seedText(String? text, String lang) =>
    lang == 'en' && text != null ? (_seedEn[text] ?? text) : text;
