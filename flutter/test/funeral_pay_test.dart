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

void main() {
  testWidgets('an unfinished funeral order leads back to the picker', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1125, 2436);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final snapshot = File('assets/demo/snapshot.json').readAsStringSync();
    final data = jsonDecode(snapshot) as Map<String, dynamic>;
    const alex = 'alex@example.com';
    SharedPreferences.setMockInitialValues({
      'mitr_locale': 'en',
      'mitr_view': 'individual',
      'mitr_session': jsonEncode({
        'account': data['people'][alex]['account'],
        'token': '${MockStore.tokenPrefix}$alex',
      }),
    });
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        prefsProvider.overrideWithValue(await SharedPreferences.getInstance()),
        mockStoreProvider.overrideWithValue(MockStore(data)),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MitrApp()),
    );
    final router = container.read(routerProvider);
    router.go('/plan/funeral/pay');
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }

    expect(
      find.text('Pick one in each of the 4 groups to pay'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('pay-pick')));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    expect(router.state.matchedLocation, '/plan/funeral');
  });
}
