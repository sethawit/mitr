import 'package:flutter_test/flutter_test.dart';
import 'package:mitr/data/mock/mock_repository.dart';
import 'package:mitr/data/mock/seed.dart';
import 'package:mitr/data/models/account.dart';
import 'package:mitr/data/models/funeral.dart';
import 'package:mitr/data/models/preparation.dart';
import 'package:mitr/data/models/therapy.dart';
import 'package:mitr/data/models/vault.dart';
import 'package:mitr/data/repositories/repositories.dart';
import 'package:shared_preferences/shared_preferences.dart';

PrepAnswer pick(String q, List<String> o) =>
    PrepAnswer(questionId: q, optionIds: o);

/// A full path choosing [topics]; every follow-up gets its first option.
List<PrepAnswer> fullPath(List<String> topics) => [
  pick('readiness', ['not_started']),
  pick('topics', topics),
  if (topics.contains('living_will') || topics.contains('unsure'))
    pick('lw_status', ['not_made']),
  if (topics.contains('funeral') || topics.contains('unsure'))
    pick('religion', ['buddhist']),
  if (topics.contains('loved_one')) pick('loved_one', ['child']),
  if (topics.contains('lawyer')) pick('will_status', ['need_lawyer']),
];

Matcher throwsAuth(String code) =>
    throwsA(isA<AuthException>().having((e) => e.code, 'code', code));

void main() {
  late MockStore store;
  MockRepository as(String? accountId) =>
      MockRepository(store, accountId: accountId, latency: Duration.zero);
  late MockRepository anon;
  late MockRepository patient;
  late MockRepository family;

  setUp(() {
    store = MockStore.memory();
    anon = as(null);
    patient = as(DemoIds.patientAccount);
    family = as(DemoIds.familyAccount);
  });

  group('accounts', () {
    test(
      'sign in checks the password; stored hash is not the password',
      () async {
        final s = await anon.signIn('SOMSRI@demo.mitr ', DemoLogins.password);
        expect(s.account.isPatient, isTrue);
        await expectLater(
          anon.signIn(DemoLogins.patientEmail, 'wrong-pass'),
          throwsAuth('wrong_credentials'),
        );
        expect(
          store.state.accounts.map((a) => a.passwordHash),
          everyElement(isNot(contains(DemoLogins.password))),
        );
      },
    );

    test(
      'forgot password: email -> question -> answer -> new password',
      () async {
        expect(
          await anon.securityQuestion(DemoLogins.patientEmail),
          SecurityQuestion.careMost,
        );
        await expectLater(
          anon.resetPassword(DemoLogins.patientEmail, 'ไม่ใช่', 'new-pass-1'),
          throwsAuth('wrong_answer'),
        );
        await anon.resetPassword(
          DemoLogins.patientEmail,
          ' น้ำใส ',
          'new-pass-1',
        );
        await anon.signIn(DemoLogins.patientEmail, 'new-pass-1');
        await expectLater(
          anon.signIn(DemoLogins.patientEmail, DemoLogins.password),
          throwsAuth('wrong_credentials'),
        );
        await expectLater(
          anon.securityQuestion('nobody@demo.mitr'),
          throwsAuth('unknown_email'),
        );
      },
    );

    test('patient sign-up keeps the onboarding plan', () async {
      final answers = fullPath(['funeral', 'loved_one']);
      final s = await anon.signUp(
        SignUpRequest(
          email: 'new@demo.mitr',
          password: 'password1',
          name: 'คุณใหม่',
          question: SecurityQuestion.firstSchool,
          answer: 'โรงเรียนวัด',
          planAnswers: answers.map((a) => a.toJson()).toList(),
        ),
      );
      final plan = (await as(s.account.id).getPlan())!;
      expect(
        plan.items.map((i) => i.id),
        containsAllInOrder(['living_will', 'funeral', 'family']),
      );
      expect(plan.renewAt.year, plan.createdAt.year + 5);
      await expectLater(
        anon.signUp(
          const SignUpRequest(
            email: 'new@demo.mitr',
            password: 'password1',
            name: 'x',
            question: SecurityQuestion.careMost,
            answer: 'x',
          ),
        ),
        throwsAuth('email_taken'),
      );
    });

    test('family sign-up joins through the invitation code once', () async {
      final info = await anon.checkInvite(DemoLogins.inviteCode.toLowerCase());
      expect(info.patientName, contains('สมศรี'));
      SignUpRequest req(String email) => SignUpRequest(
        email: email,
        password: 'password1',
        name: 'คุณมาลี',
        question: SecurityQuestion.careMost,
        answer: 'พี่',
        inviteCode: DemoLogins.inviteCode,
      );
      final s = await anon.signUp(req('malee@demo.mitr'));
      expect(s.account.role, AccountRole.family);
      expect(s.account.patientId, DemoIds.patient);
      final members = await patient.listMembers();
      expect(members.firstWhere((m) => m.id == DemoIds.sister).joined, isTrue);
      await expectLater(
        anon.signUp(req('again@demo.mitr')),
        throwsAuth('invalid_invite'),
      );
    });

    test('a new invitation code works for sign-up', () async {
      final m = await patient.invite('คุณต้น', 'หลาน');
      expect((await anon.checkInvite(m.code)).name, 'คุณต้น');
    });
  });

  group('preparation questions', () {
    test('first readiness, then topics, then follow-ups by priority', () async {
      var step = await anon.next(const []);
      expect(step.question!.id, 'readiness');
      step = await anon.next([
        pick('readiness', ['thought']),
      ]);
      expect(step.question!.id, 'topics');
      expect(
        step.question!.options.firstWhere((o) => o.id == 'unsure').exclusive,
        isTrue,
      );
      // Funeral is ticked before Living Will but Living Will is asked first.
      step = await anon.next([
        pick('readiness', ['thought']),
        pick('topics', ['message', 'funeral', 'living_will']),
      ]);
      expect(step.question!.id, 'lw_status');
      step = await anon.next([
        ...step.answers,
        pick('lw_status', ['made']),
      ]);
      expect(step.question!.id, 'religion');
      step = await anon.next([
        ...step.answers,
        pick('religion', ['muslim']),
      ]);
      expect(step.question!.id, 'message_to');
      step = await anon.next([
        ...step.answers,
        const PrepAnswer(questionId: 'message_to'),
      ]);
      expect(step.isDone, isTrue);
      expect(step.progress, 1);
      expect(step.summary, isNotNull);
      expect(step.plan.map((i) => i.id), [
        'living_will',
        'funeral',
        'message',
        'id_documents',
      ]);
      expect(
        step.plan.first.title,
        contains('Living Will'),
        reason: 'made one: tell family where it is',
      );
      expect(
        step.plan[1].detail,
        contains('24'),
        reason: 'Muslim funeral within 24 hours',
      );
    });

    test('"not sure" still covers Living Will and funeral', () async {
      final step = await anon.next(fullPath(['unsure']));
      expect(step.isDone, isTrue);
      expect(step.plan.take(2).map((i) => i.id), ['living_will', 'funeral']);
    });

    test('unticking a topic drops its follow-up answer', () async {
      final answers = fullPath(['living_will', 'funeral', 'lawyer']);
      final changed = [
        for (final a in answers)
          a.questionId == 'topics'
              ? pick('topics', ['living_will', 'funeral'])
              : a,
      ];
      final step = await anon.next(changed);
      expect(step.isDone, isTrue);
      expect(
        step.answers.map((a) => a.questionId),
        isNot(contains('will_status')),
      );
      expect(step.plan.map((i) => i.action), isNot(contains('service:lawyer')));
    });

    test('an invalid answer is asked again', () async {
      final step = await anon.next([
        pick('readiness', ['nonsense']),
      ]);
      expect(step.question!.id, 'readiness');
      expect(step.answers, isEmpty);
    });
  });

  group('plan', () {
    test(
      'ticking items and renewing keeps what is still in the plan',
      () async {
        await patient.setItemDone('living_will', true);
        var plan = (await patient.getPlan())!;
        expect(plan.isDone('living_will'), isTrue);
        expect(plan.isDone('family'), isTrue);
        expect(plan.renewDue(DateTime.now()), isFalse);

        plan = await patient.savePlan(fullPath(['living_will', 'funeral']));
        expect(plan.isDone('living_will'), isTrue);
        expect(
          plan.done,
          isNot(contains('family')),
          reason: 'no longer in the plan',
        );
      },
    );

    test('five years later the plan is due for review', () async {
      await patient.agePlan(5);
      expect((await patient.getPlan())!.renewDue(DateTime.now()), isTrue);
    });
  });

  group('funeral and payment', () {
    test('vendors come nearest first; far areas are flagged', () async {
      final near = await patient.listVendors('bangkok_noi');
      final km = near.map((v) => v.distanceKm!).toList();
      expect(km, orderedEquals([...km]..sort()));
      expect(near.first.isNear, isTrue);
      final far = await patient.listVendors('chiang_mai');
      expect(far.every((v) => !v.isNear), isTrue);
    });

    test(
      'pay only a complete order; payment locks it and ticks the plan',
      () async {
        await expectLater(
          patient.startPayment(PaymentMethod.promptPay),
          throwsStateError,
        );
        final order = await patient.saveOrder('bangkok_noi', {
          VendorKind.temple: 'tp-01',
          VendorKind.coffin: 'cf-01',
          VendorKind.flower: 'fl-01',
          VendorKind.food: 'fd-01',
        });
        expect(order.total, 18500 + 12900 + 6400 + 9600);
        final session = await patient.startPayment(PaymentMethod.promptPay);
        expect(session.amount, order.total);
        expect((await patient.refreshPayment(session.ref)).isPaid, isFalse);

        await patient.simulatePaid(session.ref);
        final paid = await patient.getOrder();
        expect(paid.isPaid, isTrue);
        expect(paid.paymentMethod, PaymentMethod.promptPay);
        expect((await patient.getPlan())!.isDone('funeral'), isTrue);
        await expectLater(
          patient.saveOrder('bangkok_noi', const {}),
          throwsA(isA<PermissionDeniedException>()),
        );
      },
    );
  });

  group('family member', () {
    test('sees only the venue and body-care company', () async {
      final v = await family.familyView();
      expect(v.patientName, contains('สมศรี'));
      expect(v.temple!.id, 'tp-01');
      expect(v.bodyCare!.id, 'cf-01');
      expect(v.paid, isFalse);
      for (final call in <Future<Object?> Function()>[
        family.getPlan,
        family.listFiles,
        family.listMessages,
        family.getOrder,
        family.listMembers,
      ]) {
        await expectLater(call(), throwsA(isA<PermissionDeniedException>()));
      }
      await expectLater(
        patient.familyView(),
        throwsA(isA<PermissionDeniedException>()),
      );
    });

    test('can tell the team about a passing, nothing else', () async {
      await family.request(ServiceKind.passing);
      expect((await family.familyView()).passingReportedAt, isNotNull);
      await expectLater(
        family.request(ServiceKind.lawyer),
        throwsA(isA<PermissionDeniedException>()),
      );
    });
  });

  group('documents', () {
    test('upload keeps name and size; messages create and update', () async {
      final f = await patient.uploadFile('id.pdf', List.filled(2048, 0));
      expect(f.sizeBytes, 2048);
      expect(
        (await patient.listFiles()).map((x) => x.name),
        contains('id.pdf'),
      );
      await patient.deleteFile(f.id);
      expect(
        (await patient.listFiles()).map((x) => x.name),
        isNot(contains('id.pdf')),
      );

      final m = await patient.saveMessage(null, 'ลูก ๆ', 'รักนะ');
      await patient.saveMessage(m.id, 'ลูก ๆ', 'รักมาก');
      final list = await patient.listMessages();
      expect(list.where((x) => x.id == m.id).single.body, 'รักมาก');
    });
  });

  group('therapy', () {
    const kid = TherapyNeed(
      recipientName: 'น้องฟ้า',
      relation: 'child',
      recipientAge: 9,
      hospitalId: 'siriraj',
      maxKm: 5,
    );

    test(
      'matches age group, language and distance; grief and nearest first',
      () async {
        final found = await patient.searchTherapists(kid);
        expect(found, isNotEmpty);
        for (final t in found) {
          expect(t.specialties, contains(TherapySpecialty.child));
          expect(t.languages, contains('th'));
          expect(t.distanceKm!, lessThanOrEqualTo(5));
        }
        expect(
          found.map((t) => t.id),
          isNot(contains('th-09')),
          reason: 'Nonthaburi is too far',
        );
        expect(found.first.specialties, contains(TherapySpecialty.grief));
        final grief = found.where(
          (t) => t.specialties.contains(TherapySpecialty.grief),
        );
        final km = grief.map((t) => t.distanceKm!).toList();
        expect(km, orderedEquals([...km]..sort()));

        final elderly = await patient.searchTherapists(
          const TherapyNeed(
            recipientName: 'แม่',
            relation: 'parent',
            recipientAge: 84,
            hospitalId: 'ramathibodi',
            maxKm: 5,
          ),
        );
        expect(
          elderly.every(
            (t) => t.specialties.contains(TherapySpecialty.elderly),
          ),
          isTrue,
        );
        final english = await patient.searchTherapists(
          const TherapyNeed(
            recipientName: 'Ann',
            relation: 'spouse',
            recipientAge: 45,
            hospitalId: 'chulalongkorn',
            maxKm: 10,
            language: 'en',
          ),
        );
        expect(english.map((t) => t.id), contains('th-07'));
      },
    );

    test(
      'after-passing sessions wait, then start when family reports the passing',
      () async {
        final plan = await patient.createTherapyPlan(
          therapistId: 'th-01',
          need: kid,
          sessions: 4,
          mode: TherapyMode.afterPassing,
        );
        expect(plan.status, TherapyStatus.draft);
        expect(plan.total, 6000);
        expect(
          (await family.familyView()).therapy,
          isEmpty,
          reason: 'unpaid is not shown',
        );

        final pay = await patient.startTherapyPayment(
          plan.id,
          PaymentMethod.card,
        );
        expect(pay.amount, 6000);
        await patient.simulatePaid(pay.ref);
        expect(
          (await patient.refreshTherapyPayment(pay.ref)).status,
          TherapyStatus.waitingActivation,
        );
        expect((await patient.getPlan())!.isDone('therapy'), isTrue);
        expect(
          (await patient.getOrder()).isPaid,
          isFalse,
          reason: 'the funeral is untouched',
        );

        final seen = (await family.familyView()).therapy.single;
        expect(seen.therapist!.name, contains('ณิชา'));
        await family.request(ServiceKind.passing);
        expect(
          (await patient.listTherapyPlans()).single.status,
          TherapyStatus.active,
        );
      },
    );

    test('sessions booked now get weekly dates and stay scheduled', () async {
      final first = DateTime(2026, 11, 2, 10);
      final plan = await patient.createTherapyPlan(
        therapistId: 'th-02',
        need: kid,
        sessions: 2,
        mode: TherapyMode.now,
        dates: [first, first.add(const Duration(days: 7))],
      );
      final pay = await patient.startTherapyPayment(
        plan.id,
        PaymentMethod.promptPay,
      );
      await patient.simulatePaid(pay.ref);
      await family.request(ServiceKind.passing);
      final after = (await patient.listTherapyPlans()).single;
      expect(after.status, TherapyStatus.scheduled);
      expect(after.dates, hasLength(2));
    });

    test('family cannot book', () async {
      await expectLater(
        family.listTherapyPlans(),
        throwsA(isA<PermissionDeniedException>()),
      );
    });
  });

  group('funeral preferences', () {
    test(
      'places of worship follow the faith; halal first for a Muslim funeral',
      () async {
        const muslim = FuneralPreferences(religion: 'muslim', food: 'halal');
        final list = await patient.listVendors('bang_kapi', prefs: muslim);
        final places = list.where((v) => v.kind == VendorKind.temple);
        expect(places.map((v) => v.id), ['tp-06']);
        expect(list.firstWhere((v) => v.kind == VendorKind.food).id, 'fd-03');

        const christian = FuneralPreferences(religion: 'christian');
        final c = await patient.listVendors('pathum_wan', prefs: christian);
        expect(c.where((v) => v.kind == VendorKind.temple).map((v) => v.id), [
          'tp-05',
        ]);

        const none = FuneralPreferences(religion: 'none');
        final all = await patient.listVendors('bangkok_noi', prefs: none);
        expect(all.where((v) => v.kind == VendorKind.temple).length, 6);
      },
    );

    test('vegetarian food ranks first', () async {
      const veg = FuneralPreferences(food: 'vegetarian');
      final list = await patient.listVendors('bang_phlat', prefs: veg);
      expect(list.firstWhere((v) => v.kind == VendorKind.food).id, 'fd-04');
    });

    test('a low budget gets the cheapest fitting near package', () async {
      const low = FuneralPreferences(
        budget: 'low',
        coffin: 'simple',
        flowers: 'colourful',
      );
      final pkg = await patient.suggestPackage('nonthaburi', low);
      expect(pkg[VendorKind.temple], 'tp-04');
      expect(pkg[VendorKind.coffin], 'cf-02');
      expect(pkg[VendorKind.flower], 'fl-03');
      final muslimLow = await patient.suggestPackage(
        'bang_kapi',
        const FuneralPreferences(
          religion: 'muslim',
          food: 'halal',
          budget: 'low',
        ),
      );
      expect(muslimLow[VendorKind.temple], 'tp-06');
      expect(muslimLow[VendorKind.food], 'fd-03');
    });

    test(
      'preferences are saved with the order and kept when picks change',
      () async {
        const prefs = FuneralPreferences(
          religion: 'christian',
          song: 'Amazing Grace',
        );
        await patient.saveOrder('pathum_wan', const {}, preferences: prefs);
        await patient.saveOrder('pathum_wan', {VendorKind.temple: 'tp-05'});
        final o = await patient.getOrder();
        expect(o.preferences?.song, 'Amazing Grace');
        expect(o.picks[VendorKind.temple], 'tp-05');
      },
    );
  });

  test('state persists through shared_preferences', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final s1 = await MockStore.load(prefs);
    await MockRepository(
      s1,
      accountId: DemoIds.patientAccount,
      latency: Duration.zero,
    ).setItemDone('funeral', true);
    final s2 = await MockStore.load(prefs);
    expect(s2.state.plans[DemoIds.patient]!.done, contains('funeral'));
    await s2.reset();
    expect((await MockStore.load(prefs)).state.plans[DemoIds.patient]!.done, {
      'family',
    });
  });
}
