import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:mitr/core/routing/app_router.dart';
import 'package:mitr/data/mock/mock_repository.dart';
import 'package:mitr/data/mock/seed.dart';

import 'helpers.dart';

void main() {
  tearDown(() => Intl.defaultLocale = 'th');

  testWidgets('TH/EN switch changes the UI, dates and persists', (
    tester,
  ) async {
    final store = MockStore.memory();
    final (_, c) = await pumpApp(
      tester,
      size: const Size(1280, 900),
      store: store,
    );
    expect(find.text('คุณคือใคร'), findsOneWidget);

    await tester.tap(find.byKey(const Key('lang-en')).first);
    await tester.pumpAndSettle();
    expect(find.text('Who are you?'), findsOneWidget);
    expect(find.text('คุณคือใคร'), findsNothing);

    await signInAs(tester, c, store, DemoIds.patientAccount);
    expect(find.textContaining('Hello'), findsOneWidget);
    expect(
      find.textContaining('2031'),
      findsWidgets,
      reason: 'review date, Gregorian',
    );
    expect(find.text('Make your Living Will'), findsOneWidget);

    c.read(routerProvider).go('/settings');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('lang-th')).first);
    await tester.pumpAndSettle();
    expect(find.text('ตั้งค่า'), findsWidgets);
    c.read(routerProvider).go('/home');
    await tester.pumpAndSettle();
    expect(find.textContaining('2574'), findsWidgets, reason: 'Buddhist year');
    expect(find.text('ทำ Living Will'), findsOneWidget);
  });
}
