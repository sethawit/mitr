import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/care.dart';
import '../models/people.dart';
import '../models/preparation.dart';
import '../models/wishes.dart';
import '../repositories/repositories.dart';
import 'care_guide_content.dart';
import '../../l10n/l10n.dart';
import 'mock_state.dart';
import 'preparation_flow.dart';
import 'seed.dart';
import 'seed_en.dart';
import 'templates.dart';

/// Holds the fictional dataset and persists it to shared_preferences.
class MockStore {
  MockStore._(this._prefs, this.state);

  static const prefsKey = 'mitr_demo_db_v3';

  final SharedPreferences? _prefs;
  MockState state;

  static Future<MockStore> load(SharedPreferences prefs) async {
    final raw = prefs.getString(prefsKey);
    if (raw != null) {
      try {
        return MockStore._(
          prefs,
          MockState.fromJson(jsonDecode(raw) as Map<String, dynamic>),
        );
      } catch (_) {
        // Corrupt or outdated demo blob: fall through to a fresh seed.
      }
    }
    final store = MockStore._(prefs, seedState(DateTime.now()));
    await store.save();
    return store;
  }

  /// In-memory only, for tests.
  factory MockStore.memory() => MockStore._(null, seedState(DateTime.now()));

  Future<void> save() async =>
      _prefs?.setString(prefsKey, jsonEncode(state.toJson()));

  Future<void> reset() async {
    state = seedState(DateTime.now());
    await save();
  }
}

/// Offline implementation of every repository. Enforces sharing scopes for
/// the demo; in remote mode FastAPI must enforce the same rules.
class MockRepository
    implements
        PatientRepository,
        WishesRepository,
        LegacyRepository,
        PreparationRepository,
        CareRepository,
        FuneralRepository,
        DemoRepository {
  MockRepository(
    this.store, {
    this.latency = const Duration(milliseconds: 150),
    this.languageCode = 'th',
  });

  final MockStore store;
  final Duration latency;

  /// Language for seed overlay, templates and generated messages. Stored data
  /// is never rewritten; translation happens on the way out.
  final String languageCode;

  AppLocalizations get _l => l10nFor(languageCode);

  MockState get _s => store.state;

  AppRepositories asBundle() => AppRepositories(
    patients: this,
    wishes: this,
    legacy: this,
    preparation: this,
    care: this,
    funeral: this,
    demo: this,
  );

  Future<T> _read<T>(T Function() f) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    return _loc(f()) as T;
  }

  Future<T> _write<T>(T Function() f) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final result = f();
    await store.save();
    return _loc(result) as T;
  }

  // ---------------------------------------------------------- localization

  String? _t(String? v) => seedText(v, languageCode);

  Map<String, dynamic> _tj(Map<String, dynamic> j, List<String> fields) => {
    ...j,
    for (final f in fields)
      if (j[f] is String) f: _t(j[f] as String),
  };

  /// Applies the English seed overlay to any value returned to the UI.
  Object? _loc(Object? v) {
    if (languageCode != 'en' || v == null) return v;
    return switch (v) {
      AccessGrant g => AccessGrant.fromJson(
        _tj(g.toJson(), ['relation', 'contactName']),
      ),
      Wish w => Wish.fromJson({
        ...w.toJson(),
        'rawAnswers': w.rawAnswers.map((k, a) => MapEntry(k, _t(a))),
      }),
      FuneralPreference f => FuneralPreference.fromJson(
        _tj(f.toJson(), ['ceremonyType', 'religion', 'venue', 'budgetRange']),
      ),
      DocumentRecord d => DocumentRecord.fromJson(
        _tj(d.toJson(), ['title', 'note']),
      ),
      InsuranceRecord i => InsuranceRecord.fromJson(
        _tj(i.toJson(), ['provider', 'policyNickname', 'contact']),
      ),
      FamilyTask t => FamilyTask.fromJson(
        _tj(t.toJson(), ['title', 'description']),
      ),
      FuneralOrganizer o => FuneralOrganizer.fromJson(
        _tj(o.toJson(), ['area', 'services']),
      ),
      FuneralRequest r => FuneralRequest.fromJson({
        ...r.toJson(),
        'minimalDetails': r.minimalDetails.map((k, a) => MapEntry(k, _t(a))),
      }),
      List<AccessGrant> l => l.map((x) => _loc(x) as AccessGrant).toList(),
      List<Wish> l => l.map((x) => _loc(x) as Wish).toList(),
      List<DocumentRecord> l =>
        l.map((x) => _loc(x) as DocumentRecord).toList(),
      List<InsuranceRecord> l =>
        l.map((x) => _loc(x) as InsuranceRecord).toList(),
      List<FamilyTask> l => l.map((x) => _loc(x) as FamilyTask).toList(),
      List<FuneralOrganizer> l =>
        l.map((x) => _loc(x) as FuneralOrganizer).toList(),
      List<FuneralRequest> l =>
        l.map((x) => _loc(x) as FuneralRequest).toList(),
      _ => v,
    };
  }

  AccessGrant? _grant(String patientId, String? contactId) {
    if (contactId == null) return null;
    for (final g in _s.grants[patientId] ?? const <AccessGrant>[]) {
      if (g.contactId == contactId) return g;
    }
    return null;
  }

  bool canView(String patientId, DemoUser viewer, ShareScope scope) {
    switch (viewer.role) {
      case UserRole.patient:
        return viewer.patientId == patientId;
      case UserRole.caregiver:
        return _grant(patientId, viewer.contactId)?.allows(scope) ?? false;
      case UserRole.organizer:
      case UserRole.admin:
        return false;
    }
  }

  void _require(String patientId, DemoUser viewer, ShareScope scope) {
    if (!canView(patientId, viewer, scope)) {
      throw PermissionDeniedException(scope);
    }
  }

  PatientSummary _patient(String id) {
    final p = _s.patients[id];
    if (p == null) throw StateError('Patient not found: $id');
    return p;
  }

  // ---------------------------------------------------------------- patients

  @override
  Future<PatientSummary> getPatient(String patientId) =>
      _read(() => _patient(patientId));

  @override
  Future<List<AccessGrant>> getAccess(String patientId) =>
      _read(() => List.of(_s.grants[patientId] ?? const <AccessGrant>[]));

  @override
  Future<AccessGrant> updateAccess(
    String patientId,
    String contactId,
    Set<ShareScope> scopes,
  ) => _write(() {
    final list = _s.grants[patientId]!;
    final i = list.indexWhere((g) => g.contactId == contactId);
    final old = list[i];
    final status = scopes.isNotEmpty
        ? 'shared'
        : (old.status == 'not_shared' ? 'not_shared' : 'revoked');
    final updated = old.copyWith(
      scopes: {...scopes},
      status: status,
      updatedAt: DateTime.now(),
    );
    list[i] = updated;
    return updated;
  });

  @override
  Future<AccessGrant> addContact(
    String patientId,
    String name,
    String relation,
    String? phone,
  ) => _write(() {
    final g = AccessGrant(
      contactId: _s.nextId('contact'),
      contactName: name,
      relation: relation,
      phone: phone,
      scopes: const {},
      status: 'not_shared',
      updatedAt: DateTime.now(),
    );
    _s.grants.putIfAbsent(patientId, () => []).add(g);
    return g;
  });

  // ------------------------------------------------------------------ wishes

  @override
  Future<Wish?> getWish(String patientId, DemoUser viewer) => _read(() {
    _require(patientId, viewer, ShareScope.careWishes);
    final versions = _s.wishVersions[patientId];
    if (versions == null || versions.isEmpty) return null;
    if (viewer.role == UserRole.patient) return versions.last;
    // Others only see the latest CONFIRMED version.
    for (final w in versions.reversed) {
      if (w.isConfirmed) return w;
    }
    return null;
  });

  @override
  Future<List<Wish>> getWishHistory(String patientId) => _read(
    () => List.of((_s.wishVersions[patientId] ?? const <Wish>[]).reversed),
  );

  @override
  Future<SummaryResult> generateSummary(Map<String, String> rawAnswers) =>
      _read(
        () => SummaryResult(
          templateWishSummary(rawAnswers, languageCode),
          'template',
        ),
      );

  @override
  Future<Wish> saveWishDraft(
    String patientId,
    Map<String, String> rawAnswers,
    String summary,
    String summarySource,
  ) => _write(() {
    final versions = _s.wishVersions.putIfAbsent(patientId, () => []);
    final now = DateTime.now();
    final last = versions.isEmpty ? null : versions.last;
    // Editing a draft updates it in place; editing a confirmed wish
    // starts a new version so the confirmed one is preserved.
    final wish = Wish(
      id: last != null && !last.isConfirmed ? last.id : _s.nextId('wish'),
      patientId: patientId,
      rawAnswers: {...rawAnswers},
      summary: summary,
      summarySource: summarySource,
      version: last == null
          ? 1
          : (last.isConfirmed ? last.version + 1 : last.version),
      status: 'draft',
      updatedAt: now,
    );
    if (last != null && !last.isConfirmed) {
      versions[versions.length - 1] = wish;
    } else {
      versions.add(wish);
    }
    final lw = _s.livingWills[patientId];
    if (lw == null || lw.status == LivingWillStatus.notStarted) {
      _s.livingWills[patientId] = LivingWill(
        patientId: patientId,
        status: LivingWillStatus.draft,
        updatedAt: now,
        documentRef: lw?.documentRef,
      );
    }
    return wish;
  });

  @override
  Future<Wish> confirmWish(String wishId) => _write(() {
    for (final versions in _s.wishVersions.values) {
      final i = versions.indexWhere((w) => w.id == wishId);
      if (i < 0) continue;
      final w = versions[i];
      final now = DateTime.now();
      final confirmed = Wish(
        id: w.id,
        patientId: w.patientId,
        rawAnswers: w.rawAnswers,
        summary: w.summary,
        summarySource: w.summarySource,
        version: w.version,
        status: 'confirmed',
        confirmedAt: now,
        updatedAt: now,
      );
      versions[i] = confirmed;
      return confirmed;
    }
    throw StateError('Wish not found: $wishId');
  });

  @override
  Future<LivingWill> getLivingWill(String patientId, DemoUser viewer) =>
      _read(() {
        _require(patientId, viewer, ShareScope.careWishes);
        return _s.livingWills[patientId] ??
            LivingWill(
              patientId: patientId,
              status: LivingWillStatus.notStarted,
              updatedAt: DateTime.now(),
            );
      });

  @override
  Future<LivingWill> updateLivingWill(
    String patientId,
    LivingWillStatus status,
    DocumentRef? documentRef,
  ) => _write(() {
    final lw = LivingWill(
      patientId: patientId,
      status: status,
      documentRef: documentRef,
      updatedAt: DateTime.now(),
    );
    _s.livingWills[patientId] = lw;
    if (documentRef != null) {
      _s.documents.removeWhere(
        (d) => d.patientId == patientId && d.id == 'doc-lw-$patientId',
      );
      _s.documents.add(
        DocumentRecord(
          id: 'doc-lw-$patientId',
          patientId: patientId,
          type: DocumentType.livingWill,
          title: documentRef.title,
          reference: documentRef.reference,
          note: documentRef.documentType,
          updatedAt: DateTime.now(),
        ),
      );
    }
    return lw;
  });

  @override
  Future<FuneralPreference> getFuneral(String patientId, DemoUser viewer) =>
      _read(() {
        _require(patientId, viewer, ShareScope.funeralWishes);
        return _s.funerals[patientId] ??
            FuneralPreference(patientId: patientId);
      });

  @override
  Future<FuneralPreference> saveFuneral(FuneralPreference preference) =>
      _write(() {
        final saved = FuneralPreference.fromJson({
          ...preference.toJson(),
          'updatedAt': DateTime.now().toUtc().toIso8601String(),
        });
        _s.funerals[preference.patientId] = saved;
        return saved;
      });

  // ------------------------------------------------------------------ legacy

  @override
  Future<List<DocumentRecord>> listDocuments(
    String patientId,
    DemoUser viewer,
  ) => _read(() {
    final docs = _s.documents.where((d) => d.patientId == patientId).toList();
    if (viewer.role == UserRole.patient) {
      if (viewer.patientId != patientId) {
        throw const PermissionDeniedException(null);
      }
      return docs;
    }
    return docs.where((d) => canView(patientId, viewer, d.type.scope)).toList();
  });

  @override
  Future<DocumentRecord> addDocument(DocumentRecord record) => _write(() {
    final r = DocumentRecord.fromJson({
      ...record.toJson(),
      'id': _s.nextId('doc'),
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
    });
    _s.documents.add(r);
    return r;
  });

  @override
  Future<List<InsuranceRecord>> listInsurance(
    String patientId,
    DemoUser viewer,
  ) => _read(() {
    _require(patientId, viewer, ShareScope.insurance);
    return _s.insurance.where((i) => i.patientId == patientId).toList();
  });

  @override
  Future<InsuranceRecord> addInsurance(InsuranceRecord record) => _write(() {
    final r = InsuranceRecord.fromJson({
      ...record.toJson(),
      'id': _s.nextId('ins'),
    });
    _s.insurance.add(r);
    return r;
  });

  @override
  Future<InsuranceRecord> updateInsuranceClaimStatus(
    String patientId,
    String insuranceId,
    String claimStatus,
  ) => _write(() {
    final i = _s.insurance.indexWhere((r) => r.id == insuranceId);
    final updated = _s.insurance[i].copyWith(claimStatus: claimStatus);
    _s.insurance[i] = updated;
    return updated;
  });

  // ------------------------------------------------------------- preparation

  @override
  Future<PrepStep> resume(String patientId) => _read(
    () => preparationStep(_s.preparation[patientId] ?? const [], languageCode),
  );

  @override
  Future<PrepStep> next(String patientId, List<PrepAnswer> answers) =>
      _write(() {
        final step = preparationStep(answers, languageCode);
        _s.preparation[patientId] = step.answers;
        return step;
      });

  // -------------------------------------------------------------------- care

  @override
  Future<List<CareGuideArticle>> listGuides() =>
      _read(() => careGuideArticles(languageCode));

  @override
  Future<GuideAnswer> askQuestion(String question) =>
      _read(() => keywordGuideAnswer(question, languageCode));

  @override
  Future<List<FamilyTask>> listTasks(String patientId, DemoUser viewer) =>
      _read(() {
        final patient = _patient(patientId);
        final isPatient =
            viewer.role == UserRole.patient && viewer.patientId == patientId;
        final grant = _grant(patientId, viewer.contactId);
        final isLinkedCaregiver =
            viewer.role == UserRole.caregiver && grant != null;
        if (!isPatient && !isLinkedCaregiver) {
          throw const PermissionDeniedException(null);
        }
        final nominee =
            patient.deathVerifiedAt != null &&
            viewer.contactId == patient.afterDeathNomineeId;
        if (!nominee) return <FamilyTask>[];
        return _s.tasks.where((t) => t.patientId == patientId).toList();
      });

  @override
  Future<FamilyTask> updateTask(
    String patientId,
    String taskId, {
    bool? isComplete,
    String? note,
  }) => _write(() => _updateTask(taskId, isComplete: isComplete, note: note));

  FamilyTask _updateTask(String taskId, {bool? isComplete, String? note}) {
    final i = _s.tasks.indexWhere((t) => t.id == taskId);
    final updated = _s.tasks[i].copyWith(isComplete: isComplete, note: note);
    _s.tasks[i] = updated;
    return updated;
  }

  // ----------------------------------------------------------------- funeral

  @override
  Future<List<FuneralOrganizer>> listOrganizers() =>
      _read(() => List.of(_s.organizers));

  @override
  Future<List<FuneralRequest>> requestsForPatient(
    String patientId,
    DemoUser viewer,
  ) => _read(() {
    _require(patientId, viewer, ShareScope.funeralWishes);
    return _s.requests.where((r) => r.patientId == patientId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  });

  @override
  Future<List<FuneralRequest>> requestsForOrganizer(String organizerId) =>
      _read(() {
        return _s.requests.where((r) => r.organizerId == organizerId).map((r) {
          final stillShared =
              _grant(
                r.patientId,
                r.requestedBy,
              )?.allows(ShareScope.funeralWishes) ??
              false;
          return stillShared
              ? r
              : r.copyWith(minimalDetails: const {}, detailsWithheld: true);
        }).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      });

  @override
  Future<FuneralRequest> createRequest(
    String patientId,
    String organizerId,
    DemoUser requester,
  ) => _write(() {
    _require(patientId, requester, ShareScope.funeralWishes);
    final pref =
        _s.funerals[patientId] ?? FuneralPreference(patientId: patientId);
    final org = _s.organizers.firstWhere((o) => o.id == organizerId);
    // Minimal funeral-only details. No diagnosis, symptoms, medication,
    // insurance or documents ever leave this method.
    // Keys are stable codes (see `funeralDetailLabel`); `disposition` holds
    // its code and is labelled in the UI.
    final details = <String, String>{
      'family': demoFamilyName,
      'contact': requester.name,
      if (pref.ceremonyType?.isNotEmpty ?? false)
        'ceremony': pref.ceremonyType!,
      'disposition': ?pref.disposition,
      if (pref.religion?.isNotEmpty ?? false) 'religion': pref.religion!,
      if (pref.venue?.isNotEmpty ?? false) 'venue': pref.venue!,
      if (pref.budgetRange?.isNotEmpty ?? false) 'budget': pref.budgetRange!,
      if (pref.flowersMusic?.isNotEmpty ?? false)
        'flowersMusic': pref.flowersMusic!,
    };
    final r = FuneralRequest(
      id: _s.nextId('fr'),
      patientId: patientId,
      organizerId: organizerId,
      organizerName: org.name,
      requestedBy: requester.contactId ?? requester.id,
      minimalDetails: details,
      status: 'requested',
      createdAt: DateTime.now(),
    );
    _s.requests.add(r);
    return r;
  });

  @override
  Future<FuneralRequest> submitQuote(String requestId, FuneralQuote quote) =>
      _write(() {
        final i = _s.requests.indexWhere((r) => r.id == requestId);
        final updated = _s.requests[i].copyWith(
          quote: quote,
          status: 'quoted',
          statusBy: _s.requests[i].organizerId,
        );
        _s.requests[i] = updated;
        return updated;
      });

  @override
  Future<FuneralRequest> updateRequestStatus(
    String requestId,
    String status,
    DemoUser actor,
  ) => _write(() {
    final i = _s.requests.indexWhere((r) => r.id == requestId);
    final r = _s.requests[i];
    final updated = r.copyWith(status: status, statusBy: actor.id);
    _s.requests[i] = updated;
    if (actor.role == UserRole.caregiver) {
      final taskId = 'ad-funeral-${r.patientId}';
      if (_s.tasks.any((t) => t.id == taskId)) {
        _updateTask(
          taskId,
          isComplete: status == 'interested',
          note: status == 'interested'
              ? _l.taskNoteInterested(r.organizerName)
              : _l.taskNoteDeclined(r.organizerName),
        );
      }
    }
    return updated;
  });

  // -------------------------------------------------------------------- demo

  @override
  Future<PatientSummary> simulateVerifiedDeath(String patientId) => _write(() {
    final p = _patient(patientId).copyWith(deathVerifiedAt: DateTime.now());
    _s.patients[patientId] = p;
    _s.tasks.removeWhere(
      (t) => t.patientId == patientId && t.category == 'after_death',
    );
    _s.tasks.addAll(afterDeathTasks(patientId));
    return p;
  });

  @override
  Future<PatientSummary> clearSimulatedDeath(String patientId) => _write(() {
    final p = _patient(patientId).copyWith(clearDeath: true);
    _s.patients[patientId] = p;
    _s.tasks.removeWhere(
      (t) => t.patientId == patientId && t.category == 'after_death',
    );
    return p;
  });

  @override
  Future<void> resetDemo() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    await store.reset();
  }
}
