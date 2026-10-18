// Renders key screens with real fonts to PNG for visual review:
//   SHOT_DIR=build/shots flutter test tool/screenshots_test.dart
// Not part of `flutter test` (lives outside test/).

// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitr/app.dart';
import 'package:mitr/core/providers.dart';
import 'package:mitr/core/routing/app_router.dart';
import 'package:mitr/core/session/session.dart';
import 'package:mitr/core/voice/voice_service.dart';
import 'package:mitr/data/mock/mock_repository.dart';
import 'package:mitr/data/mock/seed.dart';
import 'package:mitr/data/models/account.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> loadFont(String family, List<String> paths) async {
  final l = FontLoader(family);
  for (final p in paths) {
    l.addFont(Future.value(ByteData.view(File(p).readAsBytesSync().buffer)));
  }
  await l.load();
}

void main() {
  final out = Platform.environment['SHOT_DIR'] ?? 'build/shots';
  Directory(out).createSync(recursive: true);
  // (account, path, name); null account = signed out.
  final shots = [
    (null, '/welcome', 'welcome'),
    (null, '/talk', 'talk'),
    (null, '/signup', 'signup'),
    (DemoIds.patientAccount, '/home', 'home'),
    (DemoIds.patientAccount, '/plan', 'plan'),
    (DemoIds.patientAccount, '/plan/living-will', 'living_will'),
    (DemoIds.patientAccount, '/plan/funeral', 'funeral'),
    (DemoIds.patientAccount, '/plan/documents', 'documents'),
    (DemoIds.patientAccount, '/plan/therapy', 'therapy'),
    (DemoIds.patientAccount, '/plan/therapy/t/th-01', 'therapy_book'),
    (DemoIds.patientAccount, '/settings/family', 'family_manage'),
    (DemoIds.familyAccount, '/family', 'family_home'),
  ];
  for (final size in const [Size(390, 844), Size(1366, 860)]) {
    testWidgets('shots ${size.width}', (tester) async {
      await tester.runAsync(() async {
        await loadFont('Anuphan', ['assets/fonts/Anuphan-Variable.ttf']);
        await loadFont('PlexMono', ['assets/fonts/IBMPlexMono-Regular.ttf']);
        await loadFont('MaterialIcons', [
          '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/homebrew/share/flutter'}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
        ]);
      });
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      tester.view.physicalSize = size * 2;
      tester.view.devicePixelRatio = 2;
      SharedPreferences.setMockInitialValues({
        'mitr_onboarding_draft':
            '{"role":"patient","planReady":true,"answers":['
            '{"questionId":"readiness","optionIds":["thought"]},'
            '{"questionId":"topics","optionIds":["living_will","funeral","house"]}]}',
      });
      final prefs = await SharedPreferences.getInstance();
      final store = MockStore.memory();
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            prefsProvider.overrideWithValue(prefs),
            mockStoreProvider.overrideWithValue(store),
            mockLatencyProvider.overrideWithValue(Duration.zero),
            voiceServiceProvider.overrideWithValue(_SilentVoice()),
          ],
          child: const RepaintBoundary(key: Key('root'), child: MitrApp()),
        ),
      );
      await tester.pumpAndSettle();
      final c = ProviderScope.containerOf(tester.element(find.byType(MitrApp)));
      for (final (accountId, path, name) in shots) {
        final session = c.read(sessionProvider.notifier);
        if (accountId == null) {
          session.signOut();
        } else {
          final Account a = store.state.accounts
              .firstWhere((x) => x.account.id == accountId)
              .account;
          session.signIn(AuthSession(account: a, token: 'shot'));
        }
        await tester.pumpAndSettle();
        c.read(routerProvider).go(path);
        await tester.pumpAndSettle();
        final ro = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const Key('root')),
        );
        await tester.runAsync(() async {
          final img = await ro.toImage(pixelRatio: 2);
          final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
          File(
            '$out/${name}_${size.width.toInt()}.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
    });
  }
}

class _SilentVoice implements VoiceService {
  @override
  Future<bool> init() async => false;
  @override
  Future<void> listen(String lang, void Function(String, bool) onWords) async {}
  @override
  Future<void> stopListening() async {}
  @override
  Future<void> speak(String text, String lang) async {}
  @override
  Future<void> stopSpeaking() async {}
}
