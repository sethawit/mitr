import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitr/app.dart';
import 'package:mitr/core/providers.dart';
import 'package:mitr/data/mock/mock_repository.dart';
import 'package:mitr/data/mock/seed.dart';
import 'package:mitr/data/models/people.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<MockStore> pumpApp(
  WidgetTester tester, {
  Size size = const Size(430, 932),
}) async {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final store = MockStore.memory();
  await tester.pumpWidget(
    ProviderScope(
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
  return store;
}

Future<void> switchRole(WidgetTester tester, UserRole role) async {
  await tester.tap(find.byKey(const Key('role-switcher')).first);
  await tester.pumpAndSettle();
  final item = find.byKey(Key('switch-${role.name}'));
  await tester.ensureVisible(item);
  await tester.pumpAndSettle();
  await tester.tap(item);
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Journey 1: onboarding -> patient documents wishes -> caregiver sees only shared',
    (tester) async {
      await pumpApp(tester);

      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byKey(const Key('onboarding-next')));
        await tester.pumpAndSettle();
      }
      expect(find.text('เลือกบทบาทสาธิต (DEMO)'), findsOneWidget);
      await tester.tap(find.byKey(const Key('role-patient')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('home-my-wishes')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('wishes-values')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('wish-answer-matters_most')),
        'อยู่บ้านกับหลาน',
      );
      for (var i = 0; i < 5; i++) {
        await tapVisible(tester, find.byKey(const Key('wish-next')));
      }
      await tapVisible(tester, find.byKey(const Key('wish-generate')));
      expect(find.textContaining('อยู่บ้านกับหลาน'), findsWidgets);
      await tapVisible(tester, find.byKey(const Key('wish-confirm')));
      await tester.tap(find.byKey(const Key('confirm-dialog-ok')));
      await tester.pumpAndSettle();
      expect(find.textContaining('ยืนยันแล้ว'), findsWidgets);

      // Caregiver cannot see wishes before sharing.
      await switchRole(tester, UserRole.caregiver);
      await tester.tap(find.text('ความประสงค์').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('ผู้ป่วยยังไม่ได้แบ่งปัน'), findsWidgets);

      // Patient shares care + funeral wishes.
      await switchRole(tester, UserRole.patient);
      await tester.tap(find.text('ความประสงค์').last);
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const Key('wishes-contacts')));
      await tapVisible(
        tester,
        find.byKey(const Key('scope-cg-001-care_wishes')),
      );
      await tapVisible(
        tester,
        find.byKey(const Key('scope-cg-001-funeral_wishes')),
      );

      await switchRole(tester, UserRole.caregiver);
      await tester.tap(find.text('ความประสงค์').last);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('my-scope-care_wishes')), findsOneWidget);
      expect(find.textContaining('อยู่บ้านกับหลาน'), findsWidgets);
      expect(find.byKey(const Key('go-request-quote')), findsOneWidget);
    },
  );

  testWidgets(
    'Journey 2: simulated death -> caregiver checklist -> organizer quote',
    (tester) async {
      final store = await pumpApp(tester, size: const Size(1280, 900));
      final repo = MockRepository(store, latency: Duration.zero);
      await repo.updateAccess(DemoIds.patient, DemoIds.caregiver, {
        ShareScope.funeralWishes,
      });

      await tester.tap(find.byKey(const Key('onboarding-next')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ข้าม'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('role-admin')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('simulate-death')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-dialog-ok')));
      await tester.pumpAndSettle();

      await switchRole(tester, UserRole.caregiver);
      expect(find.byKey(const Key('after-death-banner')), findsOneWidget);
      await tester.tap(find.byKey(const Key('after-death-banner')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('after-death-tasks')), findsOneWidget);

      await tapVisible(tester, find.byKey(const Key('task-open-funeral')));
      await tapVisible(tester, find.byKey(const Key('organizer-org-001')));
      await tapVisible(tester, find.byKey(const Key('send-funeral-request')));
      await tester.tap(find.byKey(const Key('confirm-dialog-ok')));
      await tester.pumpAndSettle();
      expect(find.text('รอผู้จัดงานส่งใบเสนอราคา'), findsOneWidget);

      await switchRole(tester, UserRole.organizer);
      final tile = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('org-request-'),
      );
      await tester.tap(tile.first);
      await tester.pumpAndSettle();
      expect(find.textContaining('มะเร็ง'), findsNothing);
      await tester.enterText(
        find.byKey(const Key('quote-amount-field')),
        '150000',
      );
      await tester.enterText(
        find.byKey(const Key('quote-items-field')),
        'สวดอภิธรรม 3 คืน',
      );
      await tapVisible(tester, find.byKey(const Key('quote-submit')));

      await switchRole(tester, UserRole.caregiver);
      await tester.tap(find.text('งาน').last);
      await tester.pumpAndSettle();
      await tapVisible(tester, find.byKey(const Key('task-open-funeral')));
      expect(find.byKey(const Key('quote-amount')), findsOneWidget);
      final interested = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('interested-'),
      );
      await tapVisible(tester, interested.first);
      expect(find.text('ครอบครัวสนใจ'), findsOneWidget);
    },
  );

  testWidgets('Journey 3: adaptive preparation questions -> plan', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('ข้าม'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('role-patient')));
    await tester.pumpAndSettle();

    await tapVisible(tester, find.byKey(const Key('home-prepare-open')));
    Future<void> answer(String question, List<String> options) async {
      expect(find.byKey(Key('prep-q-$question')), findsOneWidget);
      for (final o in options) {
        await tapVisible(tester, find.byKey(Key('prep-opt-$o')));
      }
      await tapVisible(tester, find.byKey(const Key('prep-next')));
    }

    await answer('trusted_person', ['child']);
    await answer('assets', ['yes']);
    await answer('will', ['no_will']);
    await tapVisible(tester, find.byKey(const Key('prep-back')));
    expect(find.byKey(const Key('prep-q-will')), findsOneWidget);
    await tapVisible(tester, find.byKey(const Key('prep-back')));
    await answer('assets', ['no']);
    await answer('insurance', ['life', 'none']);
    await answer('care_wishes', ['recorded']);
    await answer('dependents', ['pets']);
    await answer('digital', ['yes']);
    await answer('religion', ['buddhist']);
    await answer('donation', ['unsure']);
    await tester.enterText(find.byKey(const Key('prep-text')), 'รักทุกคน');
    await tapVisible(tester, find.byKey(const Key('prep-next')));

    expect(find.byKey(const Key('prep-plan')), findsOneWidget);
    expect(find.byKey(const Key('prep-item-will')), findsNothing);
    expect(
      find.byKey(const Key('prep-item-insurance')),
      findsNothing,
      reason: '"none" cleared "life"',
    );
    expect(find.byKey(const Key('prep-item-pets')), findsOneWidget);
    expect(find.textContaining('สวดอภิธรรม'), findsOneWidget);

    final openFuneral = find.descendant(
      of: find.byKey(const Key('prep-item-funeral')),
      matching: find.byType(TextButton),
    );
    await tapVisible(tester, openFuneral);
    expect(find.byKey(const Key('funeral-confirm')), findsOneWidget);
  });
}
