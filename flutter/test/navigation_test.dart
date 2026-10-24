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

void main() {
  final people =
      (jsonDecode(_snapshot) as Map<String, dynamic>)['people']
          as Map<String, dynamic>;

  Future<ProviderContainer> open(
    WidgetTester tester, {
    String? who,
    Map<String, Object> prefs = const {},
  }) async {
    tester.view.physicalSize = const Size(1125, 2436);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'mitr_locale': 'en',
      if (who != null)
        'mitr_session': jsonEncode({
          'account': people[who]['account'],
          'token': '${MockStore.tokenPrefix}$who',
        }),
      ...prefs,
    });
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        prefsProvider.overrideWithValue(await SharedPreferences.getInstance()),
        mockStoreProvider.overrideWithValue(
          MockStore(jsonDecode(_snapshot) as Map<String, dynamic>),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MitrApp()),
    );
    await settle(tester);
    return container;
  }

  String at(ProviderContainer c) => c.read(routerProvider).state.uri.path;

  testWidgets('old links still open their screens', (tester) async {
    final c = await open(tester, who: 'alex@example.com');
    for (final (from, to) in [
      ('/care', '/family'),
      ('/care/tasks', '/family/tasks'),
      ('/care/activity', '/family/activity'),
      ('/funeral', '/plan/funeral'),
      ('/funeral/pay', '/plan/funeral/pay'),
      ('/plan/documents', '/family/vault'),
      ('/plan/therapy', '/family/therapy'),
      ('/settings/family', '/family/members'),
      ('/protection', '/protection'),
      ('/members', '/family/members'),
      ('/guide', '/guide'),
    ]) {
      c.read(routerProvider).go(from);
      await settle(tester);
      expect(at(c), to, reason: from);
    }
  });

  testWidgets('the welcome offers the demo people', (tester) async {
    await open(tester);
    expect(find.byKey(const Key('demo-mali@example.com')), findsOneWidget);
  });

  testWidgets('the demo offers only the planning stories', (tester) async {
    await open(tester);
    final offered = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('demo-') &&
          (w.key! as ValueKey<String>).value.endsWith('@example.com'),
    );
    expect(tester.widgetList(offered).map((w) => (w.key! as ValueKey).value), [
      'demo-mali@example.com',
      'demo-fah@example.com',
      'demo-namsai@example.com',
    ]);
  });

  testWidgets('look around first opens the guide without an account', (
    tester,
  ) async {
    final c = await open(tester);
    final explore = find.byKey(const Key('welcome-explore'));
    await tester.ensureVisible(explore);
    await settle(tester);
    await tester.tap(explore);
    await settle(tester);
    expect(at(c), '/guide');
    expect(find.text('Your wishes'), findsOneWidget);
    await tester.tap(find.byKey(const Key('guide-skip')));
    await settle(tester);
    expect(at(c), '/welcome');
  });
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}
