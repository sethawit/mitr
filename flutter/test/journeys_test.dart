import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mitr/core/providers.dart';
import 'package:mitr/core/routing/app_router.dart';
import 'package:mitr/core/session/session.dart';
import 'package:mitr/data/mock/seed.dart';
import 'package:mitr/data/models/account.dart';
import 'package:mitr/data/models/funeral.dart';
import 'package:mitr/data/models/vault.dart';
import 'package:mitr/features/documents/documents_screen.dart';

import 'fake_voice.dart';
import 'helpers.dart';

Future<void> tapKey(WidgetTester tester, String key) =>
    tapVisible(tester, find.byKey(Key(key)));

Future<void> say(WidgetTester tester, String text) async {
  await enter(tester, 'chat-input', text);
  await tapKey(tester, 'chat-send');
}

/// Taps an answer chip, scrolling the chip row to it first.
Future<void> chip(WidgetTester tester, String id) async {
  await tester.scrollUntilVisible(
    find.byKey(Key('chip-$id')),
    120,
    scrollable: find.descendant(
      of: find.byKey(const Key('chat-chips')),
      matching: find.byType(Scrollable),
    ),
  );
  await tapKey(tester, 'chip-$id');
}

/// The app goes to the background (e.g. the e-Living Will site) and back.
Future<void> leaveAndReturn(WidgetTester tester) async {
  for (final s in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(s);
  }
  await tester.pumpAndSettle();
}

String path(WidgetTester tester, dynamic c) =>
    (c.read(routerProvider) as GoRouter).state.uri.toString();

void main() {
  testWidgets(
    'Journey 1: patient tells Mitr their worries -> Living Will loop -> plan -> sign up',
    (tester) async {
      final opened = <Uri>[];
      final (store, c) = await pumpApp(
        tester,
        overrides: [
          linkOpenerProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return true;
          }),
        ],
      );
      await tapKey(tester, 'role-patient');
      expect(find.text('เราเคารพทุกการตัดสินใจของคุณ'), findsOneWidget);
      await tapKey(tester, 'respect-continue');
      expect(path(tester, c), '/talk');
      expect(find.byKey(const Key('chip-living_will')), findsOneWidget);

      await say(tester, 'กลัวว่าจะเจ็บปวดมากขึ้น และเป็นห่วงลูก');
      expect(
        c.read(draftProvider).chat.messages.map((m) => m.text),
        contains('กลัวว่าจะเจ็บปวดมากขึ้น และเป็นห่วงลูก'),
      );
      // Mitr answers the worry straight away, with the e-Living Will link.
      expect(find.byKey(const Key('card-open_e_living_will')), findsOneWidget);

      await tapKey(tester, 'open-card-open_e_living_will');
      expect(opened.single.host, 'e-livingwill.nationalhealth.or.th');
      await leaveAndReturn(tester);
      await chip(tester, 'yes');

      // "เป็นห่วงลูก" already said who, so no question about it.
      expect(find.byKey(const Key('chip-child')), findsNothing);
      // Booking a therapist needs an account first.
      expect(find.byKey(const Key('card-therapist')), findsOneWidget);
      expect(find.byKey(const Key('open-card-therapist')), findsNothing);
      await chip(tester, 'thought');
      expect(find.byKey(const Key('card-plan')), findsOneWidget);

      await tapKey(tester, 'chat-keep');
      expect(path(tester, c), '/signup');
      expect(find.byKey(const Key('plan-preview')), findsOneWidget);
      await enter(tester, 'su-name', 'คุณมะลิ');
      await enter(tester, 'su-email', 'newpatient@demo.mitr');
      await enter(tester, 'su-password', 'password1');
      await enter(tester, 'su-confirm', 'password1');
      await enter(tester, 'su-answer', 'ลูก');
      await tapKey(tester, 'su-submit');

      expect(path(tester, c), '/home');
      final plan = store.state.plans.values.last;
      expect(
        plan.answers.firstWhere((a) => a.questionId == 'lw_status').optionIds,
        ['made'],
      );
      expect(c.read(draftProvider).chat.isEmpty, isTrue);
      await tapKey(tester, 'home-plan');
      expect(
        find.text('บอกครอบครัวว่า Living Will อยู่ที่ไหน'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('item-family')), findsOneWidget);
    },
  );

  testWidgets(
    'Journey 2: after the result, the app reopens on sign-up with the plan',
    (tester) async {
      final (_, c) = await pumpApp(
        tester,
        prefs: {
          'mitr_onboarding_draft':
              '{"role":"patient","planReady":true,"chat":{"done":true,'
              '"messages":[],"slots":['
              '{"questionId":"readiness","optionIds":["mostly"]},'
              '{"questionId":"topics","optionIds":["unsure"]},'
              '{"questionId":"lw_status","optionIds":["made"]},'
              '{"questionId":"religion","optionIds":["christian"]}]}}',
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
      expect(find.text('วัดศานติธรรม'), findsOneWidget);
      expect(find.text('สงบสุข โลงศพและบริการรับศพ'), findsOneWidget);
      expect(find.text('ผู้ป่วยชำระค่าใช้จ่ายไว้แล้ว'), findsOneWidget);
      expect(
        find.text('ครัวป้าแจ่ม'),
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
    await enter(tester, 'family-name', 'คุณต้น');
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
    expect(path(tester, c), '/plan/talk');
    await say(tester, 'อยากเตรียมงานศพไว้');
    await chip(tester, 'none');
    // Signed in, the funeral card opens the funeral screen.
    expect(find.byKey(const Key('open-card-funeral')), findsOneWidget);
    await chip(tester, 'mostly');
    await tapKey(tester, 'chat-keep');
    expect(path(tester, c), '/plan');
    expect(find.byKey(const Key('renew-banner')), findsNothing);
    expect(find.byKey(const Key('item-assets')), findsNothing);
  });

  testWidgets('Journey 8: the patient speaks; Mitr answers aloud', (
    tester,
  ) async {
    final voice = FakeVoice()..nextWords = 'ห่วงแม่ที่สุด กลัวแม่อยู่คนเดียว';
    await pumpApp(
      tester,
      voice: voice,
      prefs: {'mitr_onboarding_draft': '{"role":"patient"}'},
    );
    await tapKey(tester, 'role-patient');
    await tapKey(tester, 'respect-continue');

    await tapKey(tester, 'chat-speak');
    await tapKey(tester, 'chat-mic');
    expect(find.text('ห่วงแม่ที่สุด กลัวแม่อยู่คนเดียว'), findsOneWidget);
    // Recognised as worry for a loved one, then "mother" answers who.
    expect(find.byKey(const Key('card-therapist')), findsOneWidget);
    expect(voice.spoken, isNotEmpty);
  });

  testWidgets(
    'Journey 9: therapist for a child, starting after the passing -> family sees it',
    (tester) async {
      final (store, c) = await pumpApp(tester);
      await signInAs(tester, c, store, DemoIds.patientAccount);
      c.read(routerProvider).go('/plan/therapy');
      await tester.pumpAndSettle();

      await tapKey(tester, 'rel-child');
      await enter(tester, 'therapy-name', 'น้องฟ้า');
      await enter(tester, 'therapy-age', '9');
      await tapKey(tester, 'therapy-search');
      expect(find.byKey(const Key('therapy-results')), findsOneWidget);
      expect(find.byKey(const Key('therapist-th-09')), findsNothing);
      await tapKey(tester, 'therapist-th-01');

      expect(find.text('6,000 บาท'), findsOneWidget);
      await tapKey(tester, 'therapy-continue');
      await tapKey(tester, 'pay-start');
      await tapKey(tester, 'pay-simulate');
      expect(find.text('รอเริ่มหลังจากไป'), findsOneWidget);

      c.read(sessionProvider.notifier).signOut();
      await tester.pumpAndSettle();
      await signInAs(tester, c, store, DemoIds.familyAccount);
      expect(find.textContaining('น้องฟ้า'), findsWidgets);
      await tapKey(tester, 'passing-notify');
      await tapKey(tester, 'confirm-dialog-ok');
      expect(find.text('เริ่มแล้ว'), findsOneWidget);
    },
  );

  testWidgets('Journey 10: funeral preferences -> low-cost package -> total', (
    tester,
  ) async {
    final (store, c) = await pumpApp(tester);
    await signInAs(tester, c, store, DemoIds.patientAccount);
    c.read(routerProvider).go('/plan/funeral');
    await tester.pumpAndSettle();

    await tapKey(tester, 'prefs-edit');
    await tapKey(tester, 'pref-religion-muslim');
    await enter(tester, 'pref-song', 'อัลกุรอานบทยาซีน');
    await tapKey(tester, 'pref-budget-low');
    await tapKey(tester, 'prefs-save');
    expect(store.state.orders[DemoIds.patient]!.preferences!.food, 'halal');

    expect(
      find.byKey(const Key('vendor-tp-01')),
      findsNothing,
      reason: 'not a mosque',
    );
    await tapKey(tester, 'package-use');
    await tapKey(tester, 'funeral-save');
    final picks = store.state.orders[DemoIds.patient]!.picks;
    expect(picks[VendorKind.temple], 'tp-06');
    expect(picks[VendorKind.food], 'fd-03');
    expect(picks.length, 4);
  });
}
