import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/crash_reporting.dart';
import 'data/mock/mock_store.dart';
import 'core/providers.dart';
import 'core/session/session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final AppConfig config;
  try {
    config = AppConfig.fromEnvironment();
  } on ConfigError catch (e) {
    runApp(_MisconfiguredApp(e.message));
    return;
  }
  await runReportingCrashes(config, () => _start(config));
}

Future<void> _start(AppConfig config) async {
  final prefs = await SharedPreferences.getInstance();
  final tokens = await SecureTokenStore.open();
  // Only demo builds read the recorded snapshot; the others need the API.
  final mock = config.useMock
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
        tokenStoreProvider.overrideWithValue(tokens),
        configProvider.overrideWithValue(config),
        mockStoreProvider.overrideWithValue(mock),
      ],
      child: const MitrApp(),
    ),
  );
}

/// Shown instead of the app when the build's defines are unsafe, so a bad
/// release fails visibly rather than running on the wrong data.
class _MisconfiguredApp extends StatelessWidget {
  const _MisconfiguredApp(this.reason);

  final String reason;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'แอปนี้ตั้งค่าไม่ถูกต้อง กรุณาติดตั้งเวอร์ชันล่าสุด\n'
            'This build is misconfigured. Please install the latest version.\n\n'
            '$reason',
          ),
        ),
      ),
    ),
  );
}
