import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitr/app.dart';
import 'package:mitr/core/config/app_config.dart';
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
    bool circleNav = true,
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
        configProvider.overrideWithValue(
          AppConfig(
            apiBaseUrl: AppConfig.defaultApiBaseUrl,
            environment: AppEnvironment.demo,
            circleNav: circleNav,
          ),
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

  testWidgets('each welcome situation opens first steps without an account', (
    tester,
  ) async {
    final c = await open(tester);
    expect(at(c), '/welcome');
    for (final s in Situation.values) {
      c.read(routerProvider).go('/welcome');
      await settle(tester);
      await tester.tap(find.byKey(Key('situation-${s.name}')));
      await settle(tester);
      expect(at(c), '/start/${s.name}');
      expect(find.byKey(const Key('start-lead')), findsOneWidget);
      expect(find.byKey(const Key('start-signup')), findsOneWidget);
      expect(c.read(situationProvider), s);
    }
    c.read(routerProvider).go('/start/nonsense');
    await settle(tester);
    expect(at(c), '/welcome');
    c.read(routerProvider).go('/care/vault');
    await settle(tester);
    expect(at(c), '/welcome', reason: 'private pages still need sign-in');
  });

  testWidgets('home suggests at most three steps and no funeral or score', (
    tester,
  ) async {
    final c = await open(
      tester,
      who: 'alex@example.com',
      prefs: {'mitr_guide_seen': false},
    );
    expect(at(c), '/home', reason: 'no detour through the old guide');
    expect(find.byKey(const Key('situation-preparing')), findsOneWidget);
    await tester.tap(find.byKey(const Key('situation-preparing')));
    await settle(tester);
    expect(find.byKey(const Key('next-contact')), findsOneWidget);
    expect(find.byKey(const Key('next-document')), findsOneWidget);
    expect(find.byKey(const Key('next-wishes')), findsOneWidget);
    expect(find.byKey(const Key('start-progress')), findsNothing);
    expect(find.byKey(const Key('step-funeral')), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('change-situation')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('change-situation')));
    await settle(tester);
    expect(c.read(situationProvider), isNull);
    expect(find.byKey(const Key('situation-bereaved')), findsOneWidget);
  });

  testWidgets('the tabs set whose records the app reads', (tester) async {
    final c = await open(tester, who: 'fah@example.com');
    expect(find.byKey(const Key('nav-/space')), findsOneWidget);
    await tester.tap(find.byKey(const Key('nav-/family')));
    await settle(tester);
    expect(c.read(viewProvider), AppView.family);
    expect(c.read(subjectProvider), isNotNull, reason: 'the circle she helps');
    await tester.tap(find.byKey(const Key('nav-/space')));
    await settle(tester);
    expect(c.read(viewProvider), AppView.individual);
    expect(c.read(subjectProvider), isNull, reason: 'My Space is her own');
  });

  testWidgets('old links still open their screens', (tester) async {
    final c = await open(tester, who: 'alex@example.com');
    for (final (from, to) in [
      ('/care/tasks', '/care/tasks'),
      ('/care/activity', '/care/activity'),
      ('/plan/funeral', '/funeral'),
      ('/plan/documents', '/care/vault'),
      ('/funeral/pay', '/funeral/pay'),
      ('/protection', '/protection'),
      ('/members', '/members'),
      ('/guide', '/guide'),
    ]) {
      c.read(routerProvider).go(from);
      await settle(tester);
      expect(at(c), to, reason: from);
    }
  });

  testWidgets('without the flag the welcome is unchanged', (tester) async {
    await open(tester, circleNav: false);
    expect(find.byKey(const Key('situation-preparing')), findsNothing);
    expect(find.byKey(const Key('demo-mali@example.com')), findsOneWidget);
  });

  testWidgets('the demo offers only the planning stories', (tester) async {
    await open(tester, circleNav: false);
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
    final c = await open(tester, circleNav: false);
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
