import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/providers.dart';
import 'data/mock/mock_repository.dart';
import 'data/mock/seed_en.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadSeedOverlay(rootBundle);
  final prefs = await SharedPreferences.getInstance();
  final store = await MockStore.load(prefs);
  runApp(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        mockStoreProvider.overrideWithValue(store),
      ],
      child: const MitrApp(),
    ),
  );
}
