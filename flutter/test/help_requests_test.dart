import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitr/app.dart';
import 'package:mitr/core/providers.dart';
import 'package:mitr/core/queries.dart';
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
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MitrApp()),
    );
    await settle(tester);
    return container;
  }

  testWidgets('asking for help names the kind, the place and who will see it', (
    tester,
  ) async {
    final c = await open(
      tester,
      'alex@example.com',
      prefs: {'mitr_view': 'individual'},
    );
    c.read(routerProvider).go('/care/tasks');
    await settle(tester);
    await tester.tap(find.byKey(const Key('task-add')));
    await settle(tester);
    expect(find.byKey(const Key('task-who-sees')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('task-title')), 'Dinner');
    await tester.tap(find.byKey(const Key('task-kind-meals')));
    await tester.enterText(find.byKey(const Key('task-place')), '12 Soi Ari');
    await tester.ensureVisible(find.byKey(const Key('task-save')));
    await tester.tap(find.byKey(const Key('task-save')));
    await settle(tester);
    final saved = (await c.read(reposProvider).care.listTasks()).firstWhere(
      (t) => t.title == 'Dinner',
    );
    expect((saved.category, saved.place), ('meals', '12 Soi Ari'));
    expect(find.text('Meals'), findsOneWidget);
  });

  testWidgets(
    'a helper sees whose circle it is and gives back what they took',
    (tester) async {
      const mine = 'task_6f459e2fbbf95200';
      final c = await open(
        tester,
        'fah@example.com',
        prefs: {
          'mitr_view': 'family',
          'mitr_selected_person': 'pt_85e4a803a4314475',
        },
      );
      c.read(routerProvider).go('/care/tasks');
      await settle(tester);
      final owner = (await c.read(familyViewProvider.future)).patientName;
      expect(
        find.text('Me'),
        findsNothing,
        reason: "Mali's tasks are not Fah's",
      );
      expect(find.text(owner), findsWidgets);
      await tester.ensureVisible(find.byKey(const Key('task-release-$mine')));
      await tester.tap(find.byKey(const Key('task-release-$mine')));
      await settle(tester);
      final t = (await c.read(reposProvider).care.listTasks()).firstWhere(
        (t) => t.id == mine,
      );
      expect(t.assignee, isNull);
      expect(find.byKey(const Key('task-release-$mine')), findsNothing);
    },
  );

  testWidgets('a notice from another circle opens that circle', (tester) async {
    const ploy = 'pt_94b7b9819101240b';
    final c = await open(
      tester,
      'alex@example.com',
      prefs: {'mitr_view': 'individual'},
      seed: (data) {
        final rows = data['responses']['alex@example.com']['en']['-'] as Map;
        final inbox = rows['GET /api/v1/me/notifications']['body'] as Map;
        (inbox['items'] as List).insert(0, {
          'id': 'ntf_test',
          'kind': 'task_changed',
          'text': 'Time or place changed: Dinner',
          'link': '/care/tasks?for=$ploy',
          'read': false,
          'at': '2026-10-22T03:00:00Z',
        });
      },
    );
    c.read(routerProvider).go('/notifications');
    await settle(tester);
    await tester.tap(find.text('Time or place changed: Dinner'));
    await settle(tester);
    expect(c.read(routerProvider).state.uri.toString(), '/care/tasks');
    expect(c.read(viewProvider), AppView.family);
    expect(c.read(selectedPersonProvider), ploy);
  });

  testWidgets('a request for several people hides the one-person choice', (
    tester,
  ) async {
    final c = await open(
      tester,
      'alex@example.com',
      prefs: {'mitr_view': 'individual'},
    );
    c.read(routerProvider).go('/care/tasks');
    await settle(tester);
    await tester.tap(find.byKey(const Key('task-add')));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('task-title')), 'Meal rota');
    expect(find.byKey(const Key('task-assignee')), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await tester.ensureVisible(find.byKey(const Key('task-helpers-more')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('task-helpers-more')));
      await tester.pump();
    }
    expect(find.byKey(const Key('task-assignee')), findsNothing);
    expect(find.text('Each person takes one place themselves.'), findsOne);
    await tester.ensureVisible(find.byKey(const Key('task-save')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('task-save')));
    await settle(tester);
    final saved = (await c.read(reposProvider).care.listTasks()).firstWhere(
      (t) => t.title == 'Meal rota',
    );
    expect(saved.helpersNeeded, 3);
    expect(saved.assignee, isNull);
    expect(find.text('0 of 3 helping'), findsOneWidget);
  });

  testWidgets('a helper takes the last place of a shared request', (
    tester,
  ) async {
    const mali = 'pt_85e4a803a4314475';
    const id = 'task_05324a1431694eeb';
    const full = 'task_de73fb437cccb18c';
    final c = await open(
      tester,
      'fah@example.com',
      prefs: {'mitr_view': 'family', 'mitr_selected_person': mali},
      seed: (data) {
        // Every recorded copy of the task, as the backend would answer it.
        void visit(Object? node) {
          if (node is! Map) return;
          final list = node['GET /api/v1/me/tasks']?['body'];
          for (final t in list is List ? list.cast<Map>() : const <Map>[]) {
            final helpers = {
              id: ['fm_someone_else'],
              full: ['fm_a', 'fm_b'],
            }[t['id']];
            if (helpers == null) continue;
            t
              ..['assignee'] = null
              ..['helpersNeeded'] = 2
              ..['helpers'] = helpers;
          }
          node.values.forEach(visit);
        }

        visit(data['responses']);
        (data['responses']['fah@example.com']['en'][mali]['GET /api/v1/me/family-view']['body']
                as Map)['role'] =
            'member';
      },
    );
    c.read(routerProvider).go('/care/tasks');
    await settle(tester);
    expect(find.text('1 of 2 helping'), findsOneWidget);
    expect(
      find.byKey(const Key('task-take-$full')),
      findsNothing,
      reason: 'no place left to take',
    );
    await tester.ensureVisible(find.byKey(Key('task-take-$id')));
    await tester.pump();
    expect(find.text('I can help'), findsOneWidget);
    await tester.tap(find.byKey(Key('task-take-$id')));
    await settle(tester);
    final me = (await c.read(familyViewProvider.future)).memberId;
    final t = (await c.read(reposProvider).care.listTasks()).firstWhere(
      (t) => t.id == id,
    );
    expect(t.helpers, ['fm_someone_else', me]);
    expect(find.text('2 of 2 helping'), findsNWidgets(2));
    expect(find.byKey(Key('task-take-$id')), findsNothing);
    expect(find.byKey(Key('task-release-$id')), findsOneWidget);
  });
}
