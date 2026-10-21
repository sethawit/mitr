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

  testWidgets('the status moves only on what the person did or told us', (
    tester,
  ) async {
    final opened = <Uri>[];
    final c = await open(
      tester,
      'mali@example.com',
      prefs: {'mitr_view': 'individual'},
      overrides: [
        linkOpenerProvider.overrideWithValue((uri) async {
          opened.add(uri);
          return true;
        }),
      ],
    );
    c.read(routerProvider).go('/plan/living-will');
    await settle(tester);
    Finder says(String text) => find.descendant(
      of: find.byKey(const Key('lw-status')),
      matching: find.textContaining(text),
    );
    expect(says('Not started'), findsOneWidget);
    expect(
      find.text('Mitr gives general information, not medical or legal advice.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byKey(const Key('lw-open')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('lw-open')));
    await settle(tester);
    expect(opened, hasLength(1));
    expect(says('You went to the official site on'), findsOneWidget);
    expect(says('tell someone you trust'), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('lw-done')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('lw-done')));
    await settle(tester);
    expect(says('Mitr has not checked the official record'), findsOneWidget);
    expect(says('tell someone you trust'), findsOneWidget);
    expect(
      (await c.read(reposProvider).plan.livingWill()).status,
      'user_reported_complete',
    );

    await tester.ensureVisible(find.byKey(const Key('lw-done')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('lw-done')));
    await settle(tester);
    expect(says('You went to the official site on'), findsOneWidget);
  });

  testWidgets('a link that does not open is not counted as a visit', (
    tester,
  ) async {
    final c = await open(
      tester,
      'mali@example.com',
      prefs: {'mitr_view': 'individual'},
      overrides: [linkOpenerProvider.overrideWithValue((_) async => false)],
    );
    c.read(routerProvider).go('/plan/living-will');
    await settle(tester);
    await tester.ensureVisible(find.byKey(const Key('lw-open')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('lw-open')));
    await settle(tester);
    expect(
      (await c.read(reposProvider).plan.livingWill()).status,
      'not_started',
    );
  });
}
