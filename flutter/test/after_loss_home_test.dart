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

const _namsai = 'namsai@example.com';
const _somsri = 'pt_0911d420b6522e83';
const _message = 'แม่ขอบใจที่ลูกดูแลแม่จนวันสุดท้าย';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

void main() {
  Future<ProviderContainer> open(
    WidgetTester tester,
    String who, {
    void Function(Map<String, dynamic> data)? seed,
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
    await settle(tester);
    container.read(routerProvider).go('/home');
    await settle(tester);
    return container;
  }

  /// Somsri's passing as Namsai sees it, set to [status].
  void somsri(Map<String, dynamic> data, String status) {
    for (final lang in (data['responses'][_namsai] as Map).values) {
      final view = (lang as Map)[_somsri]['GET /api/v1/me/family-view'];
      (view['body'] as Map)['passingStatus'] = status;
    }
  }

  Future<void> show(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pump();
  }

  testWidgets('before a passing is reported Home is the planning checklist', (
    tester,
  ) async {
    await open(tester, 'fah@example.com');
    expect(find.byKey(const Key('step-wishes')), findsOneWidget);
    expect(find.byKey(const Key('loss-report')), findsNothing);
    await show(tester, 'family-passing');
    expect(find.byKey(const Key('passing-notify')), findsOneWidget);
  });

  testWidgets('reporting the passing turns Home into the after-loss list', (
    tester,
  ) async {
    await open(tester, 'fah@example.com');
    await show(tester, 'passing-notify');
    await tester.tap(find.byKey(const Key('passing-notify')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('passing-send')));
    await settle(tester);

    expect(find.byKey(const Key('step-wishes')), findsNothing);
    expect(find.byKey(const Key('family-passing')), findsNothing);
    expect(find.byKey(const Key('case-reported')), findsOneWidget);
    expect(find.text('The Mitr team is checking'), findsOneWidget);
    expect(find.byKey(const Key('loss-funeral')), findsOneWidget);
    expect(find.byKey(const Key('grief-support')), findsOneWidget);
  });

  testWidgets('while the team is checking, messages stay closed', (
    tester,
  ) async {
    await open(tester, _namsai, seed: (d) => somsri(d, 'reported'));
    expect(find.byKey(const Key('case-reported')), findsOneWidget);
    expect(find.byKey(const Key('case-steps')), findsNothing);
    await show(tester, 'loss-messages');
    expect(
      find.text('Any messages left for you open once the team confirms.'),
      findsOneWidget,
    );
    expect(find.text(_message), findsNothing);
    expect(find.byKey(const Key('loss-tasks')), findsNothing);
  });

  testWidgets('once verified, the messages left for me are on Home', (
    tester,
  ) async {
    await open(tester, _namsai);
    expect(find.byKey(const Key('step-wishes')), findsNothing);
    expect(find.byKey(const Key('case-reported')), findsNothing);
    expect(find.text('The Mitr team has done 3 of 6 steps.'), findsOneWidget);
    await show(tester, 'loss-messages');
    expect(find.text(_message), findsOneWidget);
    expect(find.text('A message from คุณสมศรี'), findsOneWidget);
    await show(tester, 'loss-tasks');
    expect(
      find.descendant(
        of: find.byKey(const Key('loss-tasks')),
        matching: find.text('You'),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('15 things left.'), findsOneWidget);
  });

  testWidgets('the funeral already arranged opens read-only', (tester) async {
    final c = await open(tester, _namsai);
    final funeral = find.byKey(const Key('loss-funeral'));
    expect(
      find.descendant(of: funeral, matching: find.text('Wat Santitham (demo)')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: funeral,
        matching: find.text('Suk Sangob Coffins (demo)'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: funeral,
        matching: find.text('Not paid yet. The team will call about payment.'),
      ),
      findsOneWidget,
    );
    await show(tester, 'loss-funeral-open');
    await tester.tap(find.byKey(const Key('loss-funeral-open')));
    await settle(tester);
    expect(c.read(routerProvider).state.matchedLocation, '/plan/funeral');
    expect(find.byKey(const Key('funeral-paid')), findsOneWidget);
  });
}
