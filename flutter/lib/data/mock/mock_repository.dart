import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/account.dart';
import '../models/chat.dart';
import '../models/funeral.dart';
import '../models/preparation.dart';
import '../models/therapy.dart';
import '../models/vault.dart';
import '../repositories/repositories.dart';
import 'chat_engine.dart';
import 'funeral_match.dart';
import 'mock_state.dart';
import 'preparation_flow.dart';
import 'seed.dart';
import 'seed_en.dart';

/// Holds the fictional dataset and persists it to shared_preferences.
class MockStore {
  MockStore._(this._prefs, this.state);

  static const prefsKey = 'mitr_demo_db_v8';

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

/// Offline implementation of every repository, acting as the signed-in
/// [accountId] the way FastAPI acts on a bearer token.
class MockRepository
    implements
        AuthRepository,
        PreparationRepository,
        ChatRepository,
        PlanRepository,
        FuneralRepository,
        TherapyRepository,
        VaultRepository,
        FamilyRepository,
        ServiceRepository,
        DemoRepository {
  MockRepository(
    this.store, {
    this.accountId,
    this.latency = const Duration(milliseconds: 150),
    this.languageCode = 'th',
  });

  final MockStore store;
  final String? accountId;
  final Duration latency;

  /// Language for the seed overlay and the question flow. Stored data is
  /// never rewritten; translation happens on the way out.
  final String languageCode;

  MockState get _s => store.state;

  AppRepositories asBundle() => AppRepositories(
    auth: this,
    preparation: this,
    chat: this,
    plan: this,
    funeral: this,
    therapy: this,
    vault: this,
    family: this,
    services: this,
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

  Therapist _therapist(Therapist t) {
    if (languageCode != 'en') return t;
    final j = _tj(t.toJson(), [
      'name',
      'title',
      'clinic',
      'currentWork',
      'bio',
      'availability',
    ]);
    return Therapist.fromJson({
      ...j,
      'education': t.education.map(_t).toList(),
      'approaches': t.approaches.map(_t).toList(),
      'reviews': [
        for (final r in t.reviews)
          {'author': _t(r.author), 'rating': r.rating, 'text': _t(r.text)},
      ],
    });
  }

  TherapyPlan _plan(TherapyPlan p) => p.copyWith(
    therapist: p.therapist == null ? null : _therapist(p.therapist!),
  );

  Vendor _vendor(Vendor v) =>
      Vendor.fromJson(_tj(v.toJson(), ['name', 'area', 'detail']));

  /// Applies the English seed overlay to any value returned to the UI.
  Object? _loc(Object? v) {
    if (languageCode != 'en' || v == null) return v;
    return switch (v) {
      Vendor x => _vendor(x),
      ServiceArea a => ServiceArea.fromJson(_tj(a.toJson(), ['name'])),
      FamilyMember m => FamilyMember.fromJson(_tj(m.toJson(), ['relation'])),
      VaultFile f => VaultFile.fromJson(_tj(f.toJson(), ['name', 'note'])),
      LastMessage m => LastMessage.fromJson(
        _tj(m.toJson(), ['recipients', 'body']),
      ),
      InviteInfo i => InviteInfo(
        code: i.code,
        patientName: i.patientName,
        name: i.name,
        relation: _t(i.relation)!,
      ),
      FuneralOrder o => o.copyWith(
        vendors: o.vendors.map((k, x) => MapEntry(k, _vendor(x))),
      ),
      FamilyView f => FamilyView(
        patientName: f.patientName,
        temple: f.temple == null ? null : _vendor(f.temple!),
        bodyCare: f.bodyCare == null ? null : _vendor(f.bodyCare!),
        paid: f.paid,
        passingReportedAt: f.passingReportedAt,
        therapy: f.therapy.map(_plan).toList(),
      ),
      Therapist t => _therapist(t),
      TherapyPlan p => _plan(p),
      Hospital h => Hospital.fromJson(_tj(h.toJson(), ['name'])),
      List<Therapist> l => l.map(_therapist).toList(),
      List<TherapyPlan> l => l.map(_plan).toList(),
      List<Hospital> l => l.map((x) => _loc(x) as Hospital).toList(),
      List<Vendor> l => l.map(_vendor).toList(),
      List<ServiceArea> l => l.map((x) => _loc(x) as ServiceArea).toList(),
      List<FamilyMember> l => l.map((x) => _loc(x) as FamilyMember).toList(),
      List<VaultFile> l => l.map((x) => _loc(x) as VaultFile).toList(),
      List<LastMessage> l => l.map((x) => _loc(x) as LastMessage).toList(),
      _ => v,
    };
  }

  // ------------------------------------------------------------ who is this

  Account get _me {
    for (final a in _s.accounts) {
      if (a.account.id == accountId) return a.account;
    }
    throw const PermissionDeniedException();
  }

  /// The signed-in patient's id; family members are refused.
  String get _patientId {
    final me = _me;
    if (!me.isPatient) throw const PermissionDeniedException();
    return me.patientId;
  }

  MockAccount? _byEmail(String email) {
    final e = email.trim().toLowerCase();
    for (final a in _s.accounts) {
      if (a.account.email == e) return a;
    }
    return null;
  }

  AuthSession _session(Account a) =>
      AuthSession(account: a, token: 'mock-token:${a.id}');

  // -------------------------------------------------------------------- auth

  @override
  Future<AuthSession> signUp(SignUpRequest r) => _write(() {
    final email = r.email.trim().toLowerCase();
    if (_byEmail(email) != null) throw const AuthException('email_taken');
    final FamilyMember? invite;
    if (r.inviteCode != null) {
      invite = _invite(r.inviteCode!);
      if (invite == null || invite.joined) {
        throw const AuthException('invalid_invite');
      }
    } else {
      invite = null;
    }
    final patientId = invite?.patientId ?? _s.nextId('pt');
    final account = Account(
      id: _s.nextId('acc'),
      email: email,
      name: r.name.trim(),
      role: invite == null ? AccountRole.patient : AccountRole.family,
      patientId: patientId,
      patientName: invite == null ? null : _patientName(patientId),
    );
    _s.accounts.add(
      MockAccount(
        account: account,
        passwordHash: demoHash(email, r.password),
        question: r.question,
        answerHash: demoHash(email, normalizeAnswer(r.answer)),
      ),
    );
    if (invite != null) {
      final i = _s.members.indexOf(invite);
      _s.members[i] = invite.copyWith(joined: true);
    } else if (r.planAnswers.isNotEmpty) {
      _storePlan(patientId, r.planAnswers.map(PrepAnswer.fromJson).toList());
    }
    return _session(account);
  });

  @override
  Future<AuthSession> signIn(String email, String password) => _read(() {
    final a = _byEmail(email);
    if (a == null || a.passwordHash != demoHash(email, password)) {
      throw const AuthException('wrong_credentials');
    }
    return _session(a.account);
  });

  @override
  Future<SecurityQuestion> securityQuestion(String email) => _read(() {
    final a = _byEmail(email);
    if (a == null) throw const AuthException('unknown_email');
    return a.question;
  });

  @override
  Future<void> resetPassword(String email, String answer, String newPassword) =>
      _write(() {
        final a = _byEmail(email);
        if (a == null) throw const AuthException('unknown_email');
        if (a.answerHash != demoHash(email, normalizeAnswer(answer))) {
          throw const AuthException('wrong_answer');
        }
        final i = _s.accounts.indexOf(a);
        _s.accounts[i] = a.withPassword(demoHash(email, newPassword));
      });

  FamilyMember? _invite(String code) {
    final c = code.trim().toUpperCase();
    for (final m in _s.members) {
      if (m.code == c) return m;
    }
    return null;
  }

  String _patientName(String patientId) {
    for (final a in _s.accounts) {
      if (a.account.isPatient && a.account.patientId == patientId) {
        return a.account.name;
      }
    }
    return '';
  }

  @override
  Future<InviteInfo> checkInvite(String code) => _read(() {
    final m = _invite(code);
    if (m == null || m.joined) throw const AuthException('invalid_invite');
    return InviteInfo(
      code: m.code,
      patientName: _patientName(m.patientId),
      name: m.name,
      relation: m.relation,
    );
  });

  // ------------------------------------------------------------- preparation

  @override
  Future<PrepStep> next(List<PrepAnswer> answers) =>
      _read(() => preparationStep(answers, languageCode));

  // -------------------------------------------------------------------- chat

  @override
  Future<ChatState> send(ChatState state, ChatInput input) =>
      _read(() => chatReply(state, input, languageCode));

  // -------------------------------------------------------------------- plan

  CarePlan _storePlan(String patientId, List<PrepAnswer> answers) {
    final step = preparationStep(answers, languageCode);
    if (!step.isDone) throw StateError('Plan answers are incomplete');
    final ids = step.plan.map((i) => i.id).toSet();
    final paid = _s.orders[patientId]?.isPaid ?? false;
    return _s.plans[patientId] = CarePlan(
      items: const [],
      answers: step.answers,
      createdAt: DateTime.now(),
      // Finished items stay finished when the new plan still has them.
      done: {
        ...?_s.plans[patientId]?.done.where(ids.contains),
        if (paid) 'funeral',
      },
    );
  }

  /// Items are rebuilt from the answers so they follow the app language.
  CarePlan _withItems(CarePlan p) {
    final step = preparationStep(p.answers, languageCode);
    return CarePlan(
      items: step.plan,
      answers: p.answers,
      createdAt: p.createdAt,
      done: p.done,
      summary: step.summary,
    );
  }

  @override
  Future<CarePlan?> getPlan() => _read(() {
    final p = _s.plans[_patientId];
    return p == null ? null : _withItems(p);
  });

  @override
  Future<CarePlan> savePlan(List<PrepAnswer> answers) =>
      _write(() => _withItems(_storePlan(_patientId, answers)));

  @override
  Future<CarePlan> setItemDone(String itemId, bool done) => _write(() {
    final id = _patientId;
    final p = _s.plans[id]!;
    return _withItems(
      _s.plans[id] = p.copyWith(
        done: done ? {...p.done, itemId} : ({...p.done}..remove(itemId)),
      ),
    );
  });

  void _markDone(String patientId, String itemId) {
    final p = _s.plans[patientId];
    if (p != null) _s.plans[patientId] = p.copyWith(done: {...p.done, itemId});
  }

  // ----------------------------------------------------------------- funeral

  @override
  Future<List<ServiceArea>> listAreas() => _read(() => List.of(_s.areas));

  List<Vendor> _vendorsNear(String areaId) {
    final area = _s.areas.firstWhere((a) => a.id == areaId);
    return [
      for (final v in _s.vendors)
        v.withDistance(distanceKm(area.lat, area.lng, v.lat, v.lng)),
    ]..sort((a, b) => a.distanceKm!.compareTo(b.distanceKm!));
  }

  @override
  Future<List<Vendor>> listVendors(
    String areaId, {
    FuneralPreferences? prefs,
  }) => _read(() {
    final near = _vendorsNear(areaId);
    return prefs == null ? near : rankVendors(near, prefs);
  });

  @override
  Future<Map<VendorKind, String>> suggestPackage(
    String areaId,
    FuneralPreferences prefs,
  ) => _read(() => budgetPackage(_vendorsNear(areaId), prefs));

  FuneralOrder _order(String patientId) {
    final o = _s.orders[patientId] ?? FuneralOrder(patientId: patientId);
    final area = _s.areas.where((a) => a.id == o.areaId).firstOrNull;
    return o.copyWith(
      vendors: {
        for (final e in o.picks.entries)
          for (final v in _s.vendors)
            if (v.id == e.value)
              e.key: area == null
                  ? v
                  : v.withDistance(
                      distanceKm(area.lat, area.lng, v.lat, v.lng),
                    ),
      },
    );
  }

  @override
  Future<FuneralOrder> getOrder() => _read(() => _order(_patientId));

  @override
  Future<FuneralOrder> saveOrder(
    String areaId,
    Map<VendorKind, String> picks, {
    FuneralPreferences? preferences,
  }) => _write(() {
    final id = _patientId;
    if (_s.orders[id]?.isPaid ?? false) {
      throw const PermissionDeniedException();
    }
    _s.orders[id] = FuneralOrder(
      patientId: id,
      areaId: areaId,
      picks: {...picks},
      preferences: preferences ?? _s.orders[id]?.preferences,
    );
    return _order(id);
  });

  @override
  Future<PaymentSession> startPayment(PaymentMethod method) => _write(() {
    final id = _patientId;
    final order = _order(id);
    if (!order.isComplete || order.isPaid) {
      throw StateError('Order is not ready to pay');
    }
    final ref = _s.nextId('PAY');
    _s.payments[ref] = MockPayment(
      patientId: id,
      method: method,
      amount: order.total,
    );
    return PaymentSession(ref: ref, method: method, amount: order.total);
  });

  @override
  Future<FuneralOrder> refreshPayment(String ref) =>
      _read(() => _order(_s.payments[ref]!.patientId));

  // ----------------------------------------------------------------- therapy

  @override
  Future<List<Hospital>> listHospitals() => _read(() => List.of(_s.hospitals));

  @override
  Future<List<Therapist>> searchTherapists(TherapyNeed need) => _read(() {
    final h = _s.hospitals.firstWhere((x) => x.id == need.hospitalId);
    final found = [
      for (final t in _s.therapists)
        if (t.specialties.contains(need.ageGroup) &&
            t.languages.contains(need.language))
          t.withDistance(distanceKm(h.lat, h.lng, t.lat, t.lng)),
    ].where((t) => t.distanceKm! <= need.maxKm).toList();
    int griefFirst(Therapist t) =>
        need.grief && t.specialties.contains(TherapySpecialty.grief) ? 0 : 1;
    return found..sort((a, b) {
      final g = griefFirst(a) - griefFirst(b);
      return g != 0 ? g : a.distanceKm!.compareTo(b.distanceKm!);
    });
  });

  @override
  Future<Therapist?> getTherapist(String id) =>
      _read(() => _s.therapists.where((t) => t.id == id).firstOrNull);

  TherapyPlan _withTherapist(TherapyPlan p) => p.copyWith(
    therapist: _s.therapists.firstWhere((t) => t.id == p.therapistId),
  );

  @override
  Future<List<TherapyPlan>> listTherapyPlans() => _read(() {
    final id = _patientId;
    return _s.therapyPlans
        .where((p) => p.patientId == id)
        .map(_withTherapist)
        .toList()
        .reversed
        .toList();
  });

  @override
  Future<TherapyPlan> createTherapyPlan({
    required String therapistId,
    required TherapyNeed need,
    required int sessions,
    required TherapyMode mode,
    List<DateTime> dates = const [],
  }) => _write(() {
    final plan = TherapyPlan(
      id: _s.nextId('tp'),
      patientId: _patientId,
      therapistId: therapistId,
      need: need,
      sessions: sessions,
      mode: mode,
      status: TherapyStatus.draft,
      createdAt: DateTime.now(),
      dates: mode == TherapyMode.now ? dates : const [],
    );
    _s.therapyPlans.add(plan);
    return _withTherapist(plan);
  });

  @override
  Future<PaymentSession> startTherapyPayment(
    String planId,
    PaymentMethod method,
  ) => _write(() {
    final plan = _withTherapist(
      _s.therapyPlans.firstWhere(
        (p) => p.id == planId && p.patientId == _patientId,
      ),
    );
    if (plan.isPaid) throw StateError('Already paid');
    final ref = _s.nextId('PAY');
    _s.payments[ref] = MockPayment(
      patientId: plan.patientId,
      method: method,
      amount: plan.total,
      therapyPlanId: plan.id,
    );
    return PaymentSession(ref: ref, method: method, amount: plan.total);
  });

  @override
  Future<TherapyPlan> refreshTherapyPayment(String ref) => _read(() {
    final id = _s.payments[ref]!.therapyPlanId!;
    return _withTherapist(_s.therapyPlans.firstWhere((p) => p.id == id));
  });

  /// The family reported the passing: sessions held for it start now.
  void _activateTherapy(String patientId) {
    for (var i = 0; i < _s.therapyPlans.length; i++) {
      final p = _s.therapyPlans[i];
      if (p.patientId == patientId &&
          p.status == TherapyStatus.waitingActivation) {
        _s.therapyPlans[i] = p.copyWith(status: TherapyStatus.active);
      }
    }
  }

  // ------------------------------------------------------------------- vault

  @override
  Future<List<VaultFile>> listFiles() =>
      _read(() => List.of(_s.files[_patientId] ?? const <VaultFile>[]));

  @override
  Future<VaultFile> uploadFile(String name, List<int> bytes) => _write(() {
    final f = VaultFile(
      id: _s.nextId('file'),
      name: name,
      sizeBytes: bytes.length,
      uploadedAt: DateTime.now(),
    );
    // DEMO: only the name and size are kept; the bytes go to FastAPI.
    _s.files.putIfAbsent(_patientId, () => []).add(f);
    return f;
  });

  @override
  Future<void> deleteFile(String fileId) =>
      _write(() => _s.files[_patientId]?.removeWhere((f) => f.id == fileId));

  @override
  Future<List<LastMessage>> listMessages() =>
      _read(() => List.of(_s.messages[_patientId] ?? const <LastMessage>[]));

  @override
  Future<LastMessage> saveMessage(String? id, String recipients, String body) =>
      _write(() {
        final list = _s.messages.putIfAbsent(_patientId, () => []);
        final m = LastMessage(
          id: id ?? _s.nextId('msg'),
          recipients: recipients.trim(),
          body: body.trim(),
          updatedAt: DateTime.now(),
        );
        final i = list.indexWhere((x) => x.id == id);
        if (i < 0) {
          list.add(m);
        } else {
          list[i] = m;
        }
        return m;
      });

  @override
  Future<void> deleteMessage(String id) =>
      _write(() => _s.messages[_patientId]?.removeWhere((m) => m.id == id));

  // ------------------------------------------------------------------ family

  @override
  Future<List<FamilyMember>> listMembers() => _read(() {
    final id = _patientId;
    return _s.members.where((m) => m.patientId == id).toList();
  });

  @override
  Future<FamilyMember> invite(String name, String relation) => _write(() {
    final n = _s.nextId('fm');
    final m = FamilyMember(
      id: n,
      patientId: _patientId,
      name: name.trim(),
      relation: relation.trim(),
      // Demo codes are readable; FastAPI should issue random ones.
      code: 'MITR-${n.substring(n.length - 4)}',
      joined: false,
      createdAt: DateTime.now(),
    );
    _s.members.add(m);
    return m;
  });

  @override
  Future<FamilyView> familyView() => _read(() {
    final me = _me;
    if (me.isPatient) throw const PermissionDeniedException();
    final order = _order(me.patientId);
    final passing = _s.requests
        .where((r) => r.patientId == me.patientId)
        .where((r) => r.kind == ServiceKind.passing)
        .lastOrNull;
    return FamilyView(
      patientName: _patientName(me.patientId),
      temple: order.vendors[VendorKind.temple],
      bodyCare: order.vendors[VendorKind.coffin],
      paid: order.isPaid,
      passingReportedAt: passing?.createdAt,
      therapy: _s.therapyPlans
          .where((p) => p.patientId == me.patientId && p.isPaid)
          .map(_withTherapist)
          .toList(),
    );
  });

  // ---------------------------------------------------------------- services

  @override
  Future<List<ServiceRequest>> listRequests() => _read(() {
    final pid = _me.patientId;
    return _s.requests.where((r) => r.patientId == pid).toList();
  });

  @override
  Future<ServiceRequest> request(ServiceKind kind, {String? note}) =>
      _write(() {
        final me = _me;
        if (!me.isPatient && kind != ServiceKind.passing) {
          throw const PermissionDeniedException();
        }
        final r = ServiceRequest(
          id: _s.nextId('req'),
          patientId: me.patientId,
          kind: kind,
          createdAt: DateTime.now(),
          note: note,
        );
        _s.requests.add(r);
        if (kind == ServiceKind.passing) _activateTherapy(me.patientId);
        return r;
      });

  // -------------------------------------------------------------------- demo

  @override
  Future<void> simulatePaid(String ref) => _write(() {
    final p = _s.payments[ref]!;
    if (p.therapyPlanId case final planId?) {
      final i = _s.therapyPlans.indexWhere((x) => x.id == planId);
      final plan = _s.therapyPlans[i];
      _s.therapyPlans[i] = plan.copyWith(
        status: plan.mode == TherapyMode.now
            ? TherapyStatus.scheduled
            : TherapyStatus.waitingActivation,
        paymentRef: ref,
      );
      _markDone(p.patientId, 'therapy');
      return;
    }
    _s.orders[p.patientId] = _s.orders[p.patientId]!.copyWith(
      paidAt: DateTime.now(),
      paymentMethod: p.method,
      paymentRef: ref,
    );
    _markDone(p.patientId, 'funeral');
  });

  @override
  Future<void> agePlan(int years) => _write(() {
    final id = _patientId;
    final p = _s.plans[id]!;
    final c = p.createdAt;
    _s.plans[id] = p.copyWith(
      createdAt: DateTime(c.year - years, c.month, c.day),
    );
  });

  @override
  Future<void> resetDemo() async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    await store.reset();
  }
}
