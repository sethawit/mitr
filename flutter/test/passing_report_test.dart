import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitr/data/models/vault.dart';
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

  Future<void> dispute(WidgetTester tester) async {
    final button = find.byKey(const Key('passing-dispute'));
    await Scrollable.ensureVisible(tester.element(button), alignment: 0.5);
    await settle(tester);
    await tester.tap(find.byKey(const Key('passing-dispute')));
    await settle(tester);
    await tester.enterText(
      find.byKey(const Key('passing-dispute-note')),
      'I am alive',
    );
    await tester.tap(find.byKey(const Key('passing-dispute-send')));
    await settle(tester);
  }

  testWidgets('someone confirmed as passed away says it is wrong', (
    tester,
  ) async {
    final c = await open(
      tester,
      'mali@example.com',
      prefs: {'mitr_view': 'individual'},
      seed: (data) => reported(data, 'verified'),
    );
    c.read(routerProvider).go('/home');
    await settle(tester);
    expect(find.byKey(const Key('passing-verified')), findsOneWidget);
    await dispute(tester);
    expect(find.byKey(const Key('passing-verified')), findsNothing);
    expect(find.byKey(const Key('passing-disputed')), findsOneWidget);
    final now = await c.read(reposProvider).services.passingReport();
    expect(now.status, 'disputed');
  });

  testWidgets('family can say a confirmed passing is wrong', (tester) async {
    final c = await open(
      tester,
      'namsai@example.com',
      prefs: {'mitr_view': 'family'},
    );
    c.read(routerProvider).go('/family');
    await settle(tester);
    expect(find.byKey(const Key('case-steps')), findsOneWidget);
    await dispute(tester);
    expect(find.byKey(const Key('case-steps')), findsNothing);
    expect(find.byKey(const Key('case-disputed')), findsOneWidget);
    expect(find.byKey(const Key('grief-support')), findsNothing);
  });

  testWidgets('an invitation nobody used can be cancelled', (tester) async {
    final c = await open(
      tester,
      'mali@example.com',
      prefs: {'mitr_view': 'individual'},
    );
    c.read(routerProvider).go('/care/members');
    await settle(tester);
    const pending = 'fm_92c49773ee9a1a27';
    final revoke = find.byKey(const Key('member-revoke-$pending'));
    await Scrollable.ensureVisible(tester.element(revoke), alignment: 0.5);
    await settle(tester);
    expect(
      find.byKey(const Key('member-revoke-fm_9d076eb9a207d421')),
      findsNothing,
      reason: 'joined members have no invitation to cancel',
    );
    await tester.tap(revoke);
    await settle(tester);
    expect(find.byKey(const Key('member-$pending')), findsNothing);
    expect(
      find.text('Invitation cancelled. The code no longer works.'),
      findsOneWidget,
    );
    final left = await c.read(reposProvider).family.listMembers();
    expect(left.map((m) => m.id), isNot(contains(pending)));
  });

  testWidgets('giving a member more asks for the password again', (
    tester,
  ) async {
    final c = await open(
      tester,
      'mali@example.com',
      prefs: {'mitr_view': 'individual'},
    );
    c.read(routerProvider).go('/care/members');
    await settle(tester);
    const id = 'fm_55b7724770239ba6';
    Future<void> edit(List<String> toggle) async {
      final button = find.byKey(const Key('member-access-$id'));
      await Scrollable.ensureVisible(tester.element(button), alignment: 0.5);
      await settle(tester);
      await tester.tap(button);
      await settle(tester);
      for (final cat in toggle) {
        await tester.tap(find.byKey(Key('access-$cat')));
        await settle(tester);
      }
      await tester.tap(find.byKey(const Key('access-save')));
      await settle(tester);
    }

    Future<Set<String>> permissions() async =>
        (await c.read(reposProvider).family.listMembers())
            .firstWhere((m) => m.id == id)
            .permissions;

    await edit(['tasks']);
    expect(find.byKey(const Key('reauth-password')), findsNothing);
    expect(await permissions(), {'funeral'}, reason: 'taking away never asks');

    await edit(['vault']);
    expect(find.byKey(const Key('reauth-password')), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(await permissions(), {
      'funeral',
    }, reason: 'cancelled, nothing given');

    await edit(['vault']);
    await tester.enterText(find.byKey(const Key('reauth-password')), 'x');
    await tester.tap(find.byKey(const Key('reauth-confirm')));
    await settle(tester);
    expect(await permissions(), containsAll(['funeral', 'vault']));
    expect(c.read(stepUpProvider), isNotNull);
  });

  testWidgets('sharing a file with someone new asks for the password', (
    tester,
  ) async {
    final c = await open(
      tester,
      'mali@example.com',
      prefs: {'mitr_view': 'individual'},
    );
    c.read(routerProvider).go('/care/vault');
    await settle(tester);
    const file = 'file_955c1c463edd92aa';
    Future<void> tap(Key key) async {
      final f = find.byKey(key);
      await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
      await settle(tester);
      await tester.tap(f);
      await settle(tester);
    }

    Future<VaultFile> stored() async =>
        (await c.read(reposProvider).vault.listFiles()).firstWhere(
          (f) => f.id == file,
        );

    // The coordinator already opens it through the circle.
    await tap(const Key('file-share-$file'));
    await tap(const Key('audience-selected'));
    await tap(const Key('share-with-fm_9d076eb9a207d421'));
    await tap(const Key('file-share-save'));
    expect(find.byKey(const Key('reauth-password')), findsNothing);
    expect((await stored()).sharedWith, ['fm_9d076eb9a207d421']);

    await tap(const Key('file-share-$file'));
    await tap(const Key('share-with-fm_55b7724770239ba6'));
    await tap(const Key('file-share-save'));
    expect(find.byKey(const Key('reauth-password')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('reauth-password')), 'x');
    await tester.tap(find.byKey(const Key('reauth-confirm')));
    await settle(tester);
    expect(
      (await stored()).sharedWith,
      containsAll(['fm_9d076eb9a207d421', 'fm_55b7724770239ba6']),
    );
  });

  for (final status in ['none']) {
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
