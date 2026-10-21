import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitr/app.dart';
import 'package:mitr/core/providers.dart';
import 'package:mitr/core/routing/app_router.dart';
import 'package:mitr/data/mock/mock_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _snapshot = File('assets/demo/snapshot.json').readAsStringSync();

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

void main() {
  Future<ProviderContainer> open(
    WidgetTester tester,
    String who, {
    Map<String, Object> prefs = const {},
    void Function(Map<String, dynamic> data)? seed,
    List<dynamic> overrides = const [],
  }) async {
    tester.view.physicalSize = const Size(1125, 2436);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final data = jsonDecode(_snapshot) as Map<String, dynamic>;
    seed?.call(data);
    SharedPreferences.setMockInitialValues({
      'mitr_locale': 'en',
      'mitr_guide_seen': true,
      'mitr_session': jsonEncode({
        'account': data['people'][who]['account'],
        'token': '${MockStore.tokenPrefix}$who',
      }),
      ...prefs,
    });
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        prefsProvider.overrideWithValue(await SharedPreferences.getInstance()),
        mockStoreProvider.overrideWithValue(MockStore(data)),
        ...overrides.cast(),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MitrApp()),
    );
    await settle(tester);
    return container;
  }

  void reported(Map<String, dynamic> data, String status) {
    final langs = data['responses']['mali@example.com'] as Map;
    for (final l in langs.values) {
      (l as Map)['-']['GET /api/v1/me/passing-report'] = {
        'status': 200,
        'body': {'status': status, 'reportedAt': '2026-10-21T08:00:00Z'},
      };
    }
  }

  testWidgets('someone reported as passed away says it was a mistake', (
    tester,
  ) async {
    final c = await open(
      tester,
      'mali@example.com',
      prefs: {'mitr_view': 'individual'},
      seed: (data) => reported(data, 'reported'),
    );
    c.read(routerProvider).go('/home');
    await settle(tester);
    expect(find.text('Someone reported that you passed away'), findsOneWidget);
    await tester.tap(find.byKey(const Key('passing-withdraw')));
    await settle(tester);
    expect(find.byKey(const Key('passing-report')), findsNothing);
    expect(
      find.text('Thank you. Your family has been told it was a mistake.'),
      findsOneWidget,
    );
    final now = await c.read(reposProvider).services.passingReport();
    expect(now.status, 'none');
  });

  for (final status in ['none', 'verified']) {
    testWidgets('no mistake banner when the report is $status', (tester) async {
      final c = await open(
        tester,
        'mali@example.com',
        prefs: {'mitr_view': 'individual'},
        seed: (data) => reported(data, status),
      );
      c.read(routerProvider).go('/home');
      await settle(tester);
      expect(find.byKey(const Key('step-wishes')), findsOneWidget);
      expect(find.byKey(const Key('passing-report')), findsNothing);
    });
  }
}
