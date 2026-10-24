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

const _mali = 'pt_85e4a803a4314475';

void main() {
  final people =
      (jsonDecode(_snapshot) as Map<String, dynamic>)['people']
          as Map<String, dynamic>;

  Future<ProviderContainer> open(
    WidgetTester tester,
    String who, {
    Map<String, Object> prefs = const {},
  }) async {
    tester.view.physicalSize = const Size(1125, 2436);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'mitr_locale': 'en',
      'mitr_guide_seen': true,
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

  testWidgets('someone who helps a parent starts on the parent\'s plan', (
    tester,
  ) async {
    final c = await open(tester, 'fah@example.com');
    expect(c.read(subjectProvider), _mali);
    expect(find.text("คุณมะลิ's plan"), findsOneWidget);
  });

  testWidgets('switching to my own plan shows my own family', (tester) async {
    final c = await open(tester, 'fah@example.com');
    c.read(routerProvider).go('/family');
    await settle(tester);
    expect(find.textContaining('ต้น ใจงาม'), findsOneWidget);

    await tester.tap(find.byKey(const Key('plan-switcher')));
    await settle(tester);
    expect(find.byKey(const Key('plan-$_mali')), findsOneWidget);
    await tester.tap(find.byKey(const Key('plan-mine')));
    await settle(tester);

    expect(c.read(subjectProvider), isNull);
    expect(find.text('My plan'), findsOneWidget);
    expect(find.textContaining('ต้น ใจงาม'), findsNothing);
    expect(find.text('No one invited yet.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('plan-switcher')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('plan-$_mali')));
    await settle(tester);
    expect(c.read(subjectProvider), _mali);
    expect(find.textContaining('ต้น ใจงาม'), findsOneWidget);
  });

  testWidgets('the chosen plan is remembered', (tester) async {
    final c = await open(
      tester,
      'fah@example.com',
      prefs: {'mitr_selected_person': 'pt_f33d463b01706661'},
    );
    expect(c.read(subjectProvider), isNull);
    expect(find.text('My plan'), findsOneWidget);
  });

  testWidgets('someone with only their own plan sees no switcher', (
    tester,
  ) async {
    final c = await open(tester, 'mali@example.com');
    expect(c.read(subjectProvider), isNull);
    expect(find.byKey(const Key('plan-switcher')), findsNothing);
  });
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}
