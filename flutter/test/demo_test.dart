import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitr/core/providers.dart';
import 'package:mitr/core/session/session.dart';
import 'package:mitr/data/models/account.dart';
import 'package:mitr/data/models/chat.dart';
import 'package:mitr/data/models/funeral.dart';
import 'package:mitr/data/models/preparation.dart';
import 'package:mitr/data/models/vault.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mitr/core/network/api_client.dart';
import 'package:mitr/data/mock/mock_data_source.dart';
import 'package:mitr/data/mock/mock_store.dart';
import 'package:mitr/data/models/therapy.dart';
import 'package:mitr/data/remote/remote_repository.dart';
import 'package:mitr/data/repositories/repositories.dart';

void main() {
  late MockStore demo;
  setUp(() {
    demo = MockStore(
      jsonDecode(File('assets/demo/snapshot.json').readAsStringSync())
          as Map<String, dynamic>,
    );
  });

  AppRepositories as(
    String email, {
    String lang = 'en',
    String? subject,
    String? reauth,
  }) => RemoteRepository(
    MockDataSource(
      demo,
      token: '${MockStore.tokenPrefix}$email',
      languageCode: lang,
      subjectId: subject,
      reauthToken: reauth,
    ),
  ).asBundle();

  test('every demo person signs in to their own data', () async {
    final alex = as('alex@example.com');
    final summary = await alex.insurance.summary();
    expect(summary.policyCount, 3);
    expect((await alex.insurance.listClaims()).single.status, 'submitted');
    final dad = await as('prasert@example.com').insurance.inquiries();
    expect(dad.single.awaitingMyConsent, isTrue);
  });

  test('the Family view reads what someone shared', () async {
    final fah = as('fah@example.com');
    final mali = (await fah.auth.me()).caringFor.single.personId;
    final tasks = await as('fah@example.com', subject: mali).care.listTasks();
    expect(tasks, isNotEmpty);
  });

  test('a task someone took on cannot be taken again', () async {
    final mali = as('mali@example.com');
    final t = await mali.care.addTask(title: 'Drive to the clinic');
    final maliId = (await as(
      'fah@example.com',
    ).auth.me()).caringFor.single.personId;
    final fah = as('fah@example.com', subject: maliId);
    final taken = await fah.care.claimTask(t.id);
    expect(taken.assignee, isNotNull);
    expect(taken.assignee, isNot('patient'));
    await expectLater(
      mali.care.claimTask(t.id),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 409)),
    );
  });

  test('ticking a task is kept and seen in every language', () async {
    // The claim is on her late mother's records, seen through the Family view.
    final mum = (await as(
      'namsai@example.com',
    ).auth.me()).caringFor.single.personId;
    final namsai = as('namsai@example.com', subject: mum);
    final claim = (await namsai.insurance.listClaims()).single;
    final open = claim.tasks.firstWhere((t) => !t.isDone);
    await namsai.care.updateTask(open.id, status: 'done');
    final th = await as(
      'namsai@example.com',
      lang: 'th',
      subject: mum,
    ).insurance.listClaims();
    expect(th.single.tasks.firstWhere((t) => t.id == open.id).isDone, isTrue);
  });

  test('a policy added in the demo shows in the list', () async {
    final alex = as('alex@example.com');
    final before = (await alex.insurance.listPolicies()).length;
    final added = await alex.insurance.savePolicy(
      null,
      (await alex.insurance.listPolicies()).first,
    );
    expect(added.id, startsWith('pol_demo_'));
    expect((await alex.insurance.listPolicies()).length, before + 1);
  });

  test('therapists are narrowed to the distance asked for', () async {
    final repo = as('mali@example.com');
    final hospital = (await repo.therapy.listHospitals()).first.id;
    TherapyNeed need(double km) => TherapyNeed(
      recipientName: 'Fah',
      relation: 'child',
      recipientAge: 10,
      hospitalId: hospital,
      maxKm: km,
      language: 'th',
    );
    final near = await repo.therapy.searchTherapists(need(3));
    final far = await repo.therapy.searchTherapists(need(20));
    expect(far.length, greaterThanOrEqualTo(near.length));
    expect(near.every((t) => (t.distanceKm ?? 0) <= 3), isTrue);
  });

  test('Ask Mitr answers offline with a source and refuses advice', () async {
    final repo = as('alex@example.com');
    final turn = await repo.care.askAssistant('What is a Living Will?');
    expect(turn.sources.single.id, 'living-will');
    final th = await as(
      'alex@example.com',
      lang: 'th',
    ).care.askAssistant('เคลมประกันตอนพ่อเสียชีวิตต้องใช้เอกสารอะไร');
    expect(th.sources.single.id, 'claim-death');
    expect(
      (await repo.care.askAssistant('Which policy should I buy?')).refused,
      isTrue,
    );
  });

  test('an unknown invitation code is refused', () async {
    await expectLater(
      as('alex@example.com').auth.checkInvite('MITR-NONE00'),
      throwsA(
        isA<AuthException>().having((e) => e.code, 'code', 'invalid_invite'),
      ),
    );
  });

  test('a read the demo has no data for says so, not "not saved"', () async {
    await expectLater(
      as('nobody@example.com').insurance.summary(),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 404)),
    );
  });

  test('a real sign-in left from a live build starts signed out', () async {
    final account = demo.people['alex@example.com']['account'];
    SharedPreferences.setMockInitialValues({
      'mitr_session': jsonEncode({
        'account': account,
        'token': 'eyJ.real.token',
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        mockStoreProvider.overrideWithValue(demo),
      ],
    );
    addTearDown(c.dispose);
    expect(c.read(sessionProvider), isNull);
    expect(prefs.getString('mitr_session'), isNull);

    // A demo person stays signed in.
    c
        .read(sessionProvider.notifier)
        .signIn(
          AuthSession.fromJson({
            'account': account,
            'token': 'demo:alex@example.com',
          }),
        );
    c.invalidate(sessionProvider);
    expect(c.read(sessionProvider)?.token, 'demo:alex@example.com');
  });

  group('every feature changes the demo data', () {
    test('sign up starts a blank person who can sign in again', () async {
      final repos = as('nobody@example.com');
      final s = await repos.auth.signUp(
        const SignUpRequest(
          email: 'kim@example.com',
          password: 'x',
          name: 'Kim',
        ),
      );
      expect(s.token, 'demo:kim@example.com');
      final kim = as('kim@example.com');
      expect((await kim.insurance.summary()).policyCount, 0);
      expect(
        (await repos.auth.signIn('kim@example.com', 'any')).account.name,
        'Kim',
      );
      await kim.auth.verifyEmail('123456');
      expect((await kim.auth.me()).emailVerified, isTrue);
    });

    test('the planning conversation runs to a plan that can be kept', () async {
      final kim = as('mali@example.com');
      var state = await kim.chat.send(
        const ChatState(),
        const ChatInput.event('start'),
      );
      var turns = 0;
      while (!state.done && turns++ < 10) {
        final q = state.openQuestion;
        state = await kim.chat.send(
          state,
          q == null
              ? const ChatInput.text('ช่วยด้วย')
              : ChatInput.answer(
                  PrepAnswer(questionId: q.id, optionIds: [q.options.first.id]),
                ),
        );
      }
      expect(state.done, isTrue);
      expect(
        state.messages.where((m) => m.from == ChatSender.patient),
        isNotEmpty,
      );
      final plan = await kim.plan.savePlan(state.slots);
      expect(plan.items, isNotEmpty);
      final ticked = await kim.plan.setItemDone(plan.items.first.id, true);
      expect(ticked.done, contains(plan.items.first.id));
    });

    test('tasks, the after-loss checklist, and the family see them', () async {
      final mali = as('mali@example.com');
      final t = await mali.care.addTask(title: 'Book the hall');
      final fah = as('fah@example.com');
      final maliId = (await fah.auth.me()).caringFor.single.personId;
      final seen = await as(
        'fah@example.com',
        subject: maliId,
      ).care.listTasks();
      expect(seen.map((x) => x.title), contains('Book the hall'));
      await mali.care.deleteTask(t.id);
      expect(
        (await mali.care.listTasks()).map((x) => x.id),
        isNot(contains(t.id)),
      );
      expect(await mali.care.addAfterLossChecklist(), greaterThan(0));
    });

    test('family invitations, members and access', () async {
      final alex = as('alex@example.com');
      final m = await alex.family.invite(
        'Kao',
        'child',
        permissions: {'tasks'},
      );
      expect(m.code, startsWith('MITR-'));
      await expectLater(
        alex.family.updateMember(m.id, permissions: {'tasks', 'policies'}),
        throwsA(isA<ReauthRequiredException>()),
      );
      final again = as(
        'alex@example.com',
        reauth: await alex.auth.reauth('any'),
      );
      final updated = await again.family.updateMember(
        m.id,
        permissions: {'tasks', 'policies'},
      );
      expect(updated.permissions, containsAll(['tasks', 'policies']));
      expect((await alex.auth.checkInvite(m.code)).relation, isNotEmpty);
      final fresh = await alex.family.newInviteCode(m.id);
      expect(fresh.code, isNot(m.code));
      expect(fresh.codeExpiresAt, isNotNull);
      await expectLater(alex.auth.checkInvite(m.code), throwsA(anything));
      expect((await alex.auth.checkInvite(fresh.code)).code, fresh.code);
    });

    test('LifeVault documents, items and last messages', () async {
      final mali = as('mali@example.com');
      final f = await mali.vault.uploadFile('deed.pdf', [
        1,
        2,
        3,
      ], category: 'property');
      expect((f.name, f.sizeBytes), ('deed.pdf', 3));
      expect(await mali.vault.downloadFile(f.id), isNotEmpty);
      await mali.vault.deleteFile(f.id);
      final item = (await mali.vault.listItems()).first;
      final saved = await mali.vault.saveItem(null, item);
      expect(
        (await mali.vault.listItems()).map((x) => x.id),
        contains(saved.id),
      );
      final msg = await mali.vault.saveMessage(null, 'Ton', 'Look after mum');
      expect(
        (await mali.vault.listMessages()).map((x) => x.body),
        contains('Look after mum'),
      );
      await mali.vault.deleteMessage(msg.id);
    });

    test('funeral order, package and confirmation', () async {
      final alex = as('alex@example.com');
      final area = (await alex.funeral.listAreas()).first.id;
      final package = await alex.funeral.suggestPackage(
        area,
        const FuneralPreferences(),
      );
      expect(package, isNotEmpty);
      final order = await alex.funeral.saveOrder(area, package);
      expect(order.picks.length, package.length);
      expect((await alex.funeral.confirmOrder()).isConfirmed, isTrue);
    });

    test('therapy booking and confirmation', () async {
      final alex = as('alex@example.com');
      final hospital = (await alex.therapy.listHospitals()).first.id;
      final need = TherapyNeed(
        recipientName: 'Kao',
        relation: 'child',
        recipientAge: 8,
        hospitalId: hospital,
        maxKm: 20,
        language: 'th',
      );
      final t = (await alex.therapy.searchTherapists(need)).first;
      final plan = await alex.therapy.createTherapyPlan(
        therapistId: t.id,
        need: need,
        sessions: 4,
        mode: TherapyMode.afterPassing,
      );
      expect(plan.therapist, isNotNull);
      final booked = await alex.therapy.confirmTherapyPlan(plan.id);
      expect(booked.status, TherapyStatus.waitingActivation);
    });

    test('wishes, memorial and memories', () async {
      final mali = as('mali@example.com');
      final draft = await mali.care.draftWishes(const []);
      expect((await mali.care.approveWishes(draft)).approvedAt, isNotNull);
      await mali.care.saveMemorial('Mali', 'A teacher', false);
      await mali.care.addMemory('She loved the sea');
      final m = await mali.care.memorial();
      expect(m.story, 'A teacher');
      expect(m.memories.map((x) => x.text), contains('She loved the sea'));
      await mali.care.removeMemory(m.memories.last.id);
    });

    test('claims, inquiries and requests for help', () async {
      final alex = as('alex@example.com');
      final policy = (await alex.insurance.listPolicies()).first;
      final claim = await alex.insurance.startClaim(policy.id, 'death');
      expect(claim.tasks, isNotEmpty);
      expect(
        (await alex.care.listTasks()).map((t) => t.id),
        contains(claim.tasks.first.id),
      );
      final dad = (await alex.auth.me()).caringFor;
      expect(dad, isNotEmpty);
      final prasertId =
          demo.people['prasert@example.com']['account']['personId'] as String;
      await alex.insurance.ask('prd_term20', forPersonId: prasertId);
      final asked = await as('prasert@example.com').insurance.inquiries();
      expect(asked.where((i) => i.awaitingMyConsent).length, 2);
      await alex.services.request(ServiceKind.concierge, note: 'call me');
      await alex.insurance.askReferral();
      await alex.care.escalate('help');
    });
  });
}
