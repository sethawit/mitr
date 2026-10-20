import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'data/mock/mock_store.dart';
import 'core/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  // Until a production API is deployed the app runs on recorded demo data.
  final mock = AppConfig.fromEnvironment().useMock
      ? MockStore(
          jsonDecode(await rootBundle.loadString('assets/demo/snapshot.json'))
              as Map<String, dynamic>,
        )
      : null;
  runApp(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        mockStoreProvider.overrideWithValue(mock),
      ],
      child: const MitrApp(),
    ),
  );
}
