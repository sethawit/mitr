import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:mitr/app.dart';
import 'package:mitr/core/providers.dart';
import 'package:mitr/data/mock/mock_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> pump(
  WidgetTester tester,
  SharedPreferences prefs,
  MockStore store,
) async {
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      retry: (_, _) => null,
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        mockStoreProvider.overrideWithValue(store),
        mockLatencyProvider.overrideWithValue(Duration.zero),
      ],
      child: const MitrApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  tearDown(() => Intl.defaultLocale = 'th');

  testWidgets('TH/EN switch changes the UI, dates and persists', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'mitr_onboarding_done': true,
      'mitr_demo_role': 'patient',
    });
    final prefs = await SharedPreferences.getInstance();
    final store = MockStore.memory();

    await pump(tester, prefs, store);
    expect(find.text('หน้าหลัก'), findsWidgets);
    expect(find.textContaining('2569'), findsWidgets);

    await tester.tap(find.byKey(const Key('lang-en')).first);
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsWidgets);
    expect(find.textContaining('Hello'), findsOneWidget);
    expect(find.textContaining('2026'), findsWidgets);
    expect(find.text('หน้าหลัก'), findsNothing);
    expect(prefs.getString('mitr_locale'), 'en');

    // A fresh app with the same preferences starts in English.
    await pump(tester, prefs, store);
    expect(find.text('Home'), findsWidgets);

    await tester.tap(find.byKey(const Key('lang-th')).first);
    await tester.pumpAndSettle();
    expect(find.text('หน้าหลัก'), findsWidgets);
    expect(prefs.getString('mitr_locale'), 'th');
  });
}
