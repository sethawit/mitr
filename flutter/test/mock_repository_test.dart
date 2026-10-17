import 'package:flutter_test/flutter_test.dart';
import 'package:mitr/data/mock/mock_repository.dart';
import 'package:mitr/data/mock/seed.dart';
import 'package:mitr/data/models/care.dart';
import 'package:mitr/data/models/people.dart';
import 'package:mitr/data/models/preparation.dart';
import 'package:mitr/data/models/wishes.dart';
import 'package:mitr/data/repositories/repositories.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late MockRepository repo;
  final patient = demoUserFor(UserRole.patient);
  final caregiver = demoUserFor(UserRole.caregiver);
  const pid = DemoIds.patient;

  setUp(
    () => repo = MockRepository(MockStore.memory(), latency: Duration.zero),
  );

  Future<void> grant(String contactId, Set<ShareScope> scopes) =>
      repo.updateAccess(pid, contactId, scopes);

  Future<Wish> confirmedWish() async {
    final draft = await repo.saveWishDraft(
      pid,
      {'matters_most': 'อยู่บ้านกับครอบครัว'},
      'สรุป',
      'template',
    );
    return repo.confirmWish(draft.id);
  }

  group('selective sharing', () {
    test(
      'caregiver does not inherit access and sees updates immediately',
      () async {
        await confirmedWish();
        expect(
          () => repo.getWish(pid, caregiver),
          throwsA(isA<PermissionDeniedException>()),
        );
        expect(
          () => repo.getFuneral(pid, caregiver),
          throwsA(isA<PermissionDeniedException>()),
        );

        await grant(DemoIds.caregiver, {
          ShareScope.careWishes,
          ShareScope.funeralWishes,
        });
        expect((await repo.getWish(pid, caregiver))!.isConfirmed, isTrue);
        expect((await repo.getFuneral(pid, caregiver)).venue, isNotNull);

        final revoked = await repo.updateAccess(pid, DemoIds.caregiver, {
          ShareScope.careWishes,
        });
        expect(revoked.status, 'shared');
        expect(
          () => repo.getFuneral(pid, caregiver),
          throwsA(isA<PermissionDeniedException>()),
        );

        final none = await repo.updateAccess(pid, DemoIds.caregiver, {});
        expect(none.status, 'revoked');
      },
    );

    test('documents are filtered by their scope', () async {
      await grant(DemoIds.caregiver, {ShareScope.insurance});
      final docs = await repo.listDocuments(pid, caregiver);
      expect(docs.map((d) => d.type), everyElement(DocumentType.insurance));
      expect(
        await repo.listDocuments(pid, patient),
        hasLength(greaterThan(docs.length)),
      );
    });
  });

  group('wishes versioning', () {
    test('editing a confirmed wish creates a new draft version', () async {
      final v1 = await confirmedWish();
      final v2 = await repo.saveWishDraft(
        pid,
        {'matters_most': 'แก้ไข'},
        'สรุปใหม่',
        'template',
      );
      expect(v2.version, v1.version + 1);
      expect(v2.status, 'draft');

      await grant(DemoIds.caregiver, {ShareScope.careWishes});
      final seen = await repo.getWish(pid, caregiver);
      expect(
        seen!.id,
        v1.id,
        reason: 'others only see the latest confirmed version',
      );
      expect((await repo.getWish(pid, patient))!.id, v2.id);
      expect(await repo.getWishHistory(pid), hasLength(2));
    });

    test('template summary restates typed answers only', () async {
      final s = await repo.generateSummary({
        'matters_most': 'ได้กินข้าวกับหลาน',
      });
      expect(s.source, 'template');
      expect(s.text, contains('ได้กินข้าวกับหลาน'));
    });
  });

  group('after-death coordination', () {
    test(
      'checklist appears for the nominee only after simulated verification',
      () async {
        expect(
          (await repo.listTasks(
            pid,
            caregiver,
          )).where((t) => t.category == 'after_death'),
          isEmpty,
        );
        await repo.simulateVerifiedDeath(pid);
        final tasks = await repo.listTasks(pid, caregiver);
        expect(tasks.where((t) => t.category == 'after_death'), hasLength(6));
        expect(
          (await repo.listTasks(
            pid,
            patient,
          )).where((t) => t.category == 'after_death'),
          isEmpty,
        );
      },
    );

    test('organizer quote cycle with minimal details and task sync', () async {
      await repo.simulateVerifiedDeath(pid);
      expect(
        () => repo.createRequest(pid, DemoIds.organizer, caregiver),
        throwsA(isA<PermissionDeniedException>()),
      );
      await grant(DemoIds.caregiver, {ShareScope.funeralWishes});
      final req = await repo.createRequest(pid, DemoIds.organizer, caregiver);

      final orgView = (await repo.requestsForOrganizer(
        DemoIds.organizer,
      )).single;
      final text = orgView.minimalDetails.toString();
      expect(text, isNot(contains('มะเร็ง')));
      expect(text, isNot(contains('FOLFOX')));
      expect(text, isNot(contains('ประกัน')));
      expect(orgView.minimalDetails.keys, contains('ceremony'));

      await repo.submitQuote(
        req.id,
        FuneralQuote(
          amountThb: 150000,
          items: 'สวด 3 คืน',
          submittedAt: DateTime.now(),
        ),
      );
      final mine = (await repo.requestsForPatient(pid, caregiver)).single;
      expect(mine.status, 'quoted');
      expect(mine.quote!.amountThb, 150000);

      await repo.updateRequestStatus(req.id, 'interested', caregiver);
      final task = (await repo.listTasks(
        pid,
        caregiver,
      )).firstWhere((t) => t.id.startsWith('ad-funeral'));
      expect(task.isComplete, isTrue);

      await grant(DemoIds.caregiver, {});
      final withheld = (await repo.requestsForOrganizer(
        DemoIds.organizer,
      )).single;
      expect(withheld.detailsWithheld, isTrue);
      expect(withheld.minimalDetails, isEmpty);
    });
  });

  group('preparation questions', () {
    PrepAnswer pick(String q, List<String> o) =>
        PrepAnswer(questionId: q, optionIds: o);
    final start = [
      pick('trusted_person', ['child']),
    ];

    test('next question depends on the previous answer', () async {
      final withAssets = await repo.next(pid, [
        ...start,
        pick('assets', ['yes']),
      ]);
      expect(withAssets.question!.id, 'will');
      final noAssets = await repo.next(pid, [
        ...start,
        pick('assets', ['no']),
      ]);
      expect(noAssets.question!.id, 'insurance');
    });

    test('changing an earlier answer drops the abandoned branch', () async {
      final step = await repo.next(pid, [
        ...start,
        pick('will', ['has_will']),
        pick('assets', ['no']),
      ]);
      expect(step.answers.map((a) => a.questionId), [
        'trusted_person',
        'assets',
      ]);
    });

    test('an invalid answer keeps the same question', () async {
      final step = await repo.next(pid, [
        pick('trusted_person', ['nobody']),
      ]);
      expect(step.question!.id, 'trusted_person');
      expect(step.answers, isEmpty);
    });

    test(
      'a full path ends in a plan built from the answers and is saved',
      () async {
        final done = await repo.next(pid, [
          ...start,
          pick('assets', ['yes']),
          pick('will', ['no_will']),
          pick('insurance', ['social_security']),
          pick('care_wishes', ['want_to']),
          pick('dependents', ['children', 'pets']),
          pick('digital', ['no']),
          pick('religion', ['muslim']),
          pick('donation', ['organ']),
          const PrepAnswer(questionId: 'message'),
        ]);
        expect(done.isDone, isTrue);
        expect(done.progress, 1);
        final ids = done.plan.map((i) => i.id).toList();
        expect(
          ids,
          containsAll([
            'will',
            'social_security',
            'guardian',
            'pets',
            'donation',
          ]),
        );
        expect(ids, isNot(contains('digital')));
        expect(ids, isNot(contains('insurance')));
        final funeral = done.plan.firstWhere((i) => i.id == 'funeral');
        expect(funeral.detail, contains('มัสยิด'));
        expect(done.plan.firstWhere((i) => i.id == 'will').action, 'last_will');

        final resumed = await repo.resume(pid);
        expect(resumed.isDone, isTrue);
        expect(resumed.answers, hasLength(10));
      },
    );
  });

  test('mock state persists through shared_preferences and resets', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = await MockStore.load(prefs);
    final r = MockRepository(store, latency: Duration.zero);
    await r.updateAccess(pid, DemoIds.caregiver, {ShareScope.lastWill});

    final reloaded = await MockStore.load(prefs);
    final g = reloaded.state.grants[pid]!.firstWhere(
      (g) => g.contactId == DemoIds.caregiver,
    );
    expect(g.scopes, {ShareScope.lastWill});

    await MockRepository(reloaded, latency: Duration.zero).resetDemo();
    final again = await MockStore.load(prefs);
    expect(
      again.state.grants[pid]!
          .firstWhere((g) => g.contactId == DemoIds.caregiver)
          .scopes,
      isEmpty,
    );
  });
}
