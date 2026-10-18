import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mitr/app.dart';
import 'package:mitr/core/providers.dart';
import 'package:mitr/core/session/session.dart';
import 'package:mitr/core/voice/voice_service.dart';
import 'package:mitr/data/mock/mock_repository.dart';
import 'package:mitr/data/models/account.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_voice.dart';

/// Pumps the app on a fresh in-memory store with no latency.
Future<(MockStore, ProviderContainer)> pumpApp(
  WidgetTester tester, {
  Size size = const Size(430, 932),
  Map<String, Object> prefs = const {},
  MockStore? store,
  List<Override> overrides = const [],
  FakeVoice? voice,
}) async {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs);
  final p = await SharedPreferences.getInstance();
  final s = store ?? MockStore.memory();
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        prefsProvider.overrideWithValue(p),
        mockStoreProvider.overrideWithValue(s),
        mockLatencyProvider.overrideWithValue(Duration.zero),
        voiceServiceProvider.overrideWithValue(voice ?? FakeVoice()),
        ...overrides,
      ],
      child: const MitrApp(),
    ),
  );
  await tester.pumpAndSettle();
  return (s, ProviderScope.containerOf(tester.element(find.byType(MitrApp))));
}

/// Signs in directly, skipping the form.
Future<void> signInAs(
  WidgetTester tester,
  ProviderContainer c,
  MockStore store,
  String accountId,
) async {
  final Account a = store.state.accounts
      .firstWhere((x) => x.account.id == accountId)
      .account;
  c
      .read(sessionProvider.notifier)
      .signIn(AuthSession(account: a, token: 'mock-token:${a.id}'));
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> enter(WidgetTester tester, String key, String text) async {
  final f = find.descendant(
    of: find.byKey(Key(key)),
    matching: find.byType(EditableText),
  );
  final target = f.evaluate().isEmpty ? find.byKey(Key(key)) : f;
  await tester.ensureVisible(target);
  await tester.enterText(target, text);
  await tester.pump();
}
