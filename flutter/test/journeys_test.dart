import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mitr/core/routing/app_router.dart';
import 'package:mitr/core/session/session.dart';
import 'package:mitr/data/mock/seed.dart';
import 'package:mitr/data/models/account.dart';
import 'package:mitr/data/models/vault.dart';
import 'package:mitr/features/documents/documents_screen.dart';

import 'helpers.dart';

Future<void> tapKey(WidgetTester tester, String key) =>
    tapVisible(tester, find.byKey(Key(key)));

Future<void> answer(WidgetTester tester, List<String> options) async {
  for (final o in options) {
    await tapKey(tester, 'opt-$o');
  }
  await tapKey(tester, 'q-next');
}

String path(WidgetTester tester, dynamic c) =>
    (c.read(routerProvider) as GoRouter).state.uri.toString();

void main() {
  testWidgets(
    'Journey 1: patient onboarding -> questions -> plan -> sign up -> home to-do',
    (tester) async {
      final (store, c) = await pumpApp(tester);
      expect(find.byKey(const Key('role-patient')), findsOneWidget);
      await tapKey(tester, 'role-patient');
      expect(find.text('เราเคารพทุกการตัดสินใจของคุณ'), findsOneWidget);
      await tapKey(tester, 'respect-continue');

      expect(find.byKey(const Key('q-readiness')), findsOneWidget);
      await answer(tester, ['thought']);
      await answer(tester, ['funeral', 'living_will', 'loved_one', 'house']);
      // Living Will is asked before the funeral, whatever the tick order.
      expect(find.byKey(const Key('q-lw_status')), findsOneWidget);
      await tapKey(tester, 'q-back');
      expect(find.byKey(const Key('q-topics')), findsOneWidget);
      await tapKey(tester, 'q-next');
      await answer(tester, ['not_made']);
      await answer(tester, ['buddhist']);
      await answer(tester, ['child']);
      await answer(tester, ['cleaning']);

      expect(find.byKey(const Key('plan-preview')), findsOneWidget);
      expect(find.byKey(const Key('item-living_will')), findsOneWidget);
      expect(find.byKey(const Key('item-house')), findsOneWidget);
      await tapKey(tester, 'keep-plan');

      expect(path(tester, c), '/signup');
      expect(find.byKey(const Key('plan-preview')), findsOneWidget);
      await enter(tester, 'su-name', 'คุณทดสอบ');
      await enter(tester, 'su-email', 'tester@demo.mitr');
      await enter(tester, 'su-password', 'password1');
      await enter(tester, 'su-confirm', 'password2');
      await tapKey(tester, 'su-submit');
      expect(find.text('รหัสผ่านไม่ตรงกัน'), findsOneWidget);
      await enter(tester, 'su-confirm', 'password1');
      await enter(tester, 'su-answer', 'แม่');
      await tapKey(tester, 'su-submit');

      expect(path(tester, c), '/home');
      expect(find.textContaining('คุณทดสอบ'), findsOneWidget);
      expect(find.byKey(const Key('home-plan')), findsOneWidget);
      expect(c.read(draftProvider).answers, isEmpty);
      await tapKey(tester, 'done-living_will');
      expect(find.byKey(const Key('item-living_will')), findsNothing);
      // A service item asks the team to call.
      await tapKey(tester, 'open-house');
      await tapKey(tester, 'confirm-dialog-ok');
      expect(store.state.requests.single.kind, ServiceKind.cleaning);

      await tapKey(tester, 'home-plan');
      expect(path(tester, c), '/plan');
      await tapKey(tester, 'open-living_will');
      expect(find.byKey(const Key('lw-open')), findsOneWidget);
      expect(find.byKey(const Key('lw-tell')), findsOneWidget);
    },
  );

  testWidgets(
    'Journey 2: after the result, the app reopens on sign-up with the plan',
    (tester) async {
      final (_, c) = await pumpApp(
        tester,
        prefs: {
          'mitr_onboarding_draft':
              '{"role":"patient","planReady":true,"answers":['
              '{"questionId":"readiness","optionIds":["mostly"]},'
              '{"questionId":"topics","optionIds":["unsure"]},'
              '{"questionId":"lw_status","optionIds":["made"]},'
              '{"questionId":"religion","optionIds":["christian"]}]}',
        },
      );
      expect(path(tester, c), '/signup');
      expect(find.byKey(const Key('plan-preview')), findsOneWidget);
      await tapKey(tester, 'to-signin');
      expect(find.byKey(const Key('plan-preview')), findsOneWidget);

      // Signing in replaces the saved plan with the one just made.
      await tapKey(tester, 'demo-fill-patient');
      await tapKey(tester, 'si-submit');
      expect(path(tester, c), '/home');
      await tapKey(tester, 'home-plan');
      expect(find.byKey(const Key('item-family')), findsNothing);
      expect(
        find.text('บอกครอบครัวว่า Living Will อยู่ที่ไหน'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Journey 3: wrong password, then forgot password with the question',
    (tester) async {
      final (_, c) = await pumpApp(tester);
      await tapKey(tester, 'welcome-signin');
      await enter(tester, 'si-email', DemoLogins.patientEmail);
      await enter(tester, 'si-password', 'not-it-123');
      await tapKey(tester, 'si-submit');
      expect(find.byKey(const Key('si-error')), findsOneWidget);

      await tapKey(tester, 'to-forgot');
      await enter(tester, 'fp-email', DemoLogins.patientEmail);
      await tapKey(tester, 'fp-submit');
      expect(find.text('คุณห่วงใยใครมากที่สุด'), findsOneWidget);
      await enter(tester, 'fp-answer', 'ใครก็ได้');
      await enter(tester, 'fp-password', 'brand-new-1');
      await enter(tester, 'fp-confirm', 'brand-new-1');
      await tapKey(tester, 'fp-submit');
      expect(find.byKey(const Key('fp-error')), findsOneWidget);
      await enter(tester, 'fp-answer', 'น้ำใส');
      await tapKey(tester, 'fp-submit');
      expect(path(tester, c), '/signin');

      await enter(tester, 'si-email', DemoLogins.patientEmail);
      await enter(tester, 'si-password', 'brand-new-1');
      await tapKey(tester, 'si-submit');
      expect(path(tester, c), '/home');
    },
  );

  testWidgets(
    'Journey 4: funeral picks -> PromptPay -> family sees venue and company',
    (tester) async {
      final (store, c) = await pumpApp(tester);
      await signInAs(tester, c, store, DemoIds.patientAccount);
      c.read(routerProvider).go('/plan/funeral');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('funeral-pay')), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('funeral-pay')))
            .onPressed,
        isNull,
        reason: 'flowers and food not picked yet',
      );
      await tapKey(tester, 'vendor-fl-01');
      await tapKey(tester, 'vendor-fd-01');
      expect(find.text('47,400 บาท'), findsOneWidget);
      await tapKey(tester, 'funeral-pay');

      expect(path(tester, c), '/plan/funeral/pay');
      await tapKey(tester, 'pay-start');
      expect(find.byKey(const Key('pay-pending')), findsOneWidget);
      await tapKey(tester, 'pay-check');
      expect(find.text('ยังไม่ได้รับการชำระเงิน'), findsOneWidget);
      await tapKey(tester, 'pay-simulate');
      expect(find.byKey(const Key('funeral-paid')), findsOneWidget);
      expect(store.state.orders[DemoIds.patient]!.isPaid, isTrue);

      c.read(sessionProvider.notifier).signOut();
      await tester.pumpAndSettle();
      await signInAs(tester, c, store, DemoIds.familyAccount);
      expect(path(tester, c), '/family');
      expect(find.text('วัดศานติธรรม (DEMO)'), findsOneWidget);
      expect(find.text('สงบสุข โลงศพและบริการรับศพ (DEMO)'), findsOneWidget);
      expect(find.text('ผู้ป่วยชำระค่าใช้จ่ายไว้แล้ว'), findsOneWidget);
      expect(
        find.text('ครัวป้าแจ่ม (DEMO)'),
        findsNothing,
        reason: 'food is not shared',
      );
      await tapKey(tester, 'passing-notify');
      await tapKey(tester, 'confirm-dialog-ok');
      expect(find.byKey(const Key('passing-notify')), findsNothing);
      expect(store.state.requests.single.kind, ServiceKind.passing);
    },
  );

  testWidgets('Journey 5: patient invites family; family joins with the code', (
    tester,
  ) async {
    final (store, c) = await pumpApp(tester);
    await signInAs(tester, c, store, DemoIds.patientAccount);
    await tapKey(tester, 'nav-/settings');
    await tapKey(tester, 'settings-family');
    await tapKey(tester, 'family-add');
    await enter(tester, 'family-name', 'คุณต้น (DEMO)');
    await enter(tester, 'family-relation', 'หลานชาย');
    await tapKey(tester, 'family-invite');
    final code = tester
        .widget<SelectableText>(find.byKey(const Key('family-new-code')))
        .data!;
    await tester.tap(find.text('เข้าใจแล้ว'));
    await tester.pumpAndSettle();

    await tapKey(tester, 'nav-/settings');
    await tapKey(tester, 'sign-out');
    await tapKey(tester, 'confirm-dialog-ok');
    expect(path(tester, c), '/welcome');

    await tapKey(tester, 'role-family');
    await enter(tester, 'invite-code', 'MITR-0000');
    await tapKey(tester, 'invite-check');
    expect(find.text('รหัสเชิญไม่ถูกต้องหรือถูกใช้ไปแล้ว'), findsOneWidget);
    await enter(tester, 'invite-code', code);
    await tapKey(tester, 'invite-check');
    expect(find.textContaining('หลานชาย'), findsOneWidget);
    await enter(tester, 'su-email', 'ton@demo.mitr');
    await enter(tester, 'su-password', 'password1');
    await enter(tester, 'su-confirm', 'password1');
    await enter(tester, 'su-answer', 'ยาย');
    await tapKey(tester, 'su-submit');

    expect(path(tester, c), '/family');
    expect(c.read(accountProvider)!.role, AccountRole.family);
    expect(find.byKey(const Key('family-temple')), findsOneWidget);
  });

  testWidgets('Journey 6: documents upload and a message to loved ones', (
    tester,
  ) async {
    final (store, c) = await pumpApp(
      tester,
      overrides: [
        filePickerProvider.overrideWithValue(
          () async => (name: 'deed.pdf', bytes: List.filled(3000, 1)),
        ),
      ],
    );
    await signInAs(tester, c, store, DemoIds.patientAccount);
    c.read(routerProvider).go('/plan/documents');
    await tester.pumpAndSettle();
    await tapKey(tester, 'file-upload');
    expect(find.text('deed.pdf'), findsOneWidget);

    await tapKey(tester, 'message-new');
    await enter(tester, 'message-to', 'คุณวิทยา');
    await enter(tester, 'message-body', 'ขอบใจที่ดูแลแม่เสมอ');
    await tapKey(tester, 'message-save');
    expect(find.text('ถึง คุณวิทยา'), findsOneWidget);
    expect(store.state.messages[DemoIds.patient]!.length, 2);
  });

  testWidgets('Journey 7: five years later the plan asks for a review', (
    tester,
  ) async {
    final (store, c) = await pumpApp(tester);
    await signInAs(tester, c, store, DemoIds.patientAccount);
    expect(find.byKey(const Key('renew-banner')), findsNothing);
    await tapKey(tester, 'nav-/settings');
    await tapKey(tester, 'demo-age-plan');
    await tapKey(tester, 'nav-/home');
    expect(find.byKey(const Key('renew-banner')), findsOneWidget);

    await tapKey(tester, 'renew-start');
    await answer(tester, ['mostly']);
    await answer(tester, ['funeral']);
    await answer(tester, ['none']);
    await tapKey(tester, 'renew-save');
    expect(path(tester, c), '/plan');
    expect(find.byKey(const Key('renew-banner')), findsNothing);
    expect(find.byKey(const Key('item-assets')), findsNothing);
  });
}
