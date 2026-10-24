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
    void Function(Map<String, dynamic> data)? seed,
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
    final data = jsonDecode(_snapshot) as Map<String, dynamic>;
    seed?.call(data);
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
    await settle(tester);
    return container;
  }

  const steps = [
    'wishes',
    'approve',
    'living-will',
    'funeral',
    'family',
    'sharing',
    'documents',
    'messages',
    'therapy',
  ];
  const patientSteps = {'approve', 'living-will', 'sharing', 'messages'};

  Finder inStep(String step, Finder f) =>
      find.descendant(of: find.byKey(Key('step-$step')), matching: f);

  Future<void> show(WidgetTester tester, String step) async {
    await tester.ensureVisible(find.byKey(Key('step-$step')));
    await tester.pump();
  }

  testWidgets('on my own plan every step is mine', (tester) async {
    await open(tester, 'mali@example.com');
    for (final s in steps) {
      await show(tester, s);
      expect(inStep(s, find.text('You')), findsOneWidget, reason: s);
      expect(inStep(s, find.byKey(const Key('step-owner-note'))), findsNothing);
    }
  });

  testWidgets('on a parent\'s plan their own steps carry their name', (
    tester,
  ) async {
    await open(tester, 'fah@example.com');
    for (final s in steps) {
      await show(tester, s);
      final theirs = patientSteps.contains(s);
      expect(
        inStep(s, find.text(theirs ? 'คุณมะลิ' : 'You')),
        findsOneWidget,
        reason: s,
      );
    }
  });

  testWidgets('a step that is theirs cannot be started for them', (
    tester,
  ) async {
    final c = await open(
      tester,
      'fah@example.com',
      seed: (data) {
        final rows = data['responses']['fah@example.com']['en'][_mali] as Map;
        (rows['GET /api/v1/me/wishes']['body'] as Map)['approvedAt'] = null;
      },
    );
    await show(tester, 'approve');
    expect(
      inStep('approve', find.text('คุณมะลิ does this step.')),
      findsOneWidget,
    );
    expect(inStep('approve', find.byKey(const Key('step-go'))), findsNothing);
    await tester.tap(find.byKey(const Key('step-approve')));
    await settle(tester);
    expect(c.read(routerProvider).state.uri.path, '/home');
  });

  testWidgets('the step to do next is the first one I can do', (tester) async {
    await open(
      tester,
      'fah@example.com',
      seed: (data) {
        final rows = data['responses']['fah@example.com']['en'][_mali] as Map;
        (rows['GET /api/v1/me/wishes']['body'] as Map)['approvedAt'] = null;
        rows['GET /api/v1/me/therapy-plans']['body'] = [];
      },
    );
    // Approving the wishes is not done but is not Fah's to do, so the
    // highlight skips it.
    for (final s in steps.where((s) => s != 'therapy')) {
      await show(tester, s);
      expect(inStep(s, find.byType(FilledButton)), findsNothing, reason: s);
    }
    await show(tester, 'therapy');
    expect(inStep('therapy', find.byType(FilledButton)), findsOneWidget);
  });
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}
