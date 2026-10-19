import '../../core/network/api_client.dart';
import '../../core/network/api_paths.dart';
import '../models/account.dart';
import '../models/care.dart';
import '../models/chat.dart';
import '../models/funeral.dart';
import '../models/preparation.dart';
import '../models/therapy.dart';
import '../models/vault.dart';
import '../repositories/repositories.dart';

/// FastAPI-backed implementation (`../backend`). Paths come from [ApiPaths].
/// The server decides access from the bearer token.
class RemoteRepository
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
        ConfigRepository,
        CareRepository {
  RemoteRepository(this.api);

  final ApiClient api;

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
    config: this,
    care: this,
  );

  /// 403 becomes [PermissionDeniedException]; a 4xx whose `detail` is a known
  /// auth code becomes [AuthException].
  Future<dynamic> _guard(Future<dynamic> Function() call) async {
    try {
      return await call();
    } on ApiException catch (e) {
      if (e.statusCode == 403) throw const PermissionDeniedException();
      const authCodes = {
        'email_taken',
        'wrong_credentials',
        'unknown_email',
        'wrong_answer',
        'invalid_invite',
      };
      if (authCodes.contains(e.message)) throw AuthException(e.message);
      rethrow;
    }
  }

  List<T> _list<T>(dynamic json, T Function(Map<String, dynamic>) f) {
    final raw = json is Map
        ? (json['items'] ?? json['data'] ?? const [])
        : json;
    return (raw as List).map((e) => f(e as Map<String, dynamic>)).toList();
  }

  Map<String, dynamic> _obj(dynamic json) => json as Map<String, dynamic>;

  // -------------------------------------------------------------------- auth

  @override
  Future<AuthSession> signUp(SignUpRequest request) async =>
      AuthSession.fromJson(
        _obj(await _guard(() => api.post(ApiPaths.signUp, request.toJson()))),
      );

  @override
  Future<AuthSession> signIn(String email, String password) async =>
      AuthSession.fromJson(
        _obj(
          await _guard(
            () => api.post(ApiPaths.signIn, {
              'email': email,
              'password': password,
            }),
          ),
        ),
      );

  @override
  Future<SecurityQuestion> securityQuestion(String email) async {
    final j = _obj(
      await _guard(() => api.post(ApiPaths.forgotQuestion, {'email': email})),
    );
    return SecurityQuestion.fromCode(j['securityQuestion'] as String?);
  }

  @override
  Future<void> resetPassword(String email, String answer, String newPassword) =>
      _guard(
        () => api.post(ApiPaths.forgotReset, {
          'email': email,
          'securityAnswer': answer,
          'newPassword': newPassword,
        }),
      );

  @override
  Future<InviteInfo> checkInvite(String code) async => InviteInfo.fromJson(
    _obj(
      await _guard(() => api.get(ApiPaths.invite(code.trim().toUpperCase()))),
    ),
  );

  // ------------------------------------------------------------- preparation

  @override
  Future<PrepStep> next(List<PrepAnswer> answers) async => PrepStep.fromJson(
    _obj(
      await _guard(
        () => api.post(ApiPaths.preparationNext, {
          'answers': answers.map((a) => a.toJson()).toList(),
        }),
      ),
    ),
  );

  // -------------------------------------------------------------------- chat

  @override
  Future<ChatState> send(ChatState state, ChatInput input) async =>
      ChatState.fromJson(
        _obj(
          await _guard(
            () => api.post(ApiPaths.chatNext, {
              'state': state.toJson(),
              'input': input.toJson(),
            }),
          ),
        ),
      );

  // -------------------------------------------------------------------- plan

  @override
  Future<CarePlan?> getPlan() async {
    try {
      return CarePlan.fromJson(
        _obj(await _guard(() => api.get(ApiPaths.plan))),
      );
    } on ApiException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  @override
  Future<CarePlan> savePlan(List<PrepAnswer> answers) async =>
      CarePlan.fromJson(
        _obj(
          await _guard(
            () => api.put(ApiPaths.plan, {
              'answers': answers.map((a) => a.toJson()).toList(),
            }),
          ),
        ),
      );

  @override
  Future<CarePlan> setItemDone(String itemId, bool done) async =>
      CarePlan.fromJson(
        _obj(
          await _guard(
            () => api.patch(ApiPaths.planItem(itemId), {'done': done}),
          ),
        ),
      );

  // ----------------------------------------------------------------- funeral

  @override
  Future<List<ServiceArea>> listAreas() async => _list(
    await _guard(() => api.get(ApiPaths.funeralAreas)),
    ServiceArea.fromJson,
  );

  @override
  Future<List<Vendor>> listVendors(
    String areaId, {
    FuneralPreferences? prefs,
  }) async => _list(
    await _guard(
      () => api.get(
        ApiPaths.funeralVendors,
        query: {
          'area': areaId,
          if (prefs != null)
            for (final e in prefs.toJson().entries)
              if (e.value != null) e.key: '${e.value}',
        },
      ),
    ),
    Vendor.fromJson,
  );

  @override
  Future<Map<VendorKind, String>> suggestPackage(
    String areaId,
    FuneralPreferences prefs,
  ) async {
    final j = _obj(
      await _guard(
        () => api.post(ApiPaths.funeralPackage, {
          'areaId': areaId,
          'preferences': prefs.toJson(),
        }),
      ),
    );
    return {
      for (final e in j.entries) VendorKind.fromName(e.key): e.value as String,
    };
  }

  @override
  Future<FuneralOrder> getOrder() async => FuneralOrder.fromJson(
    _obj(await _guard(() => api.get(ApiPaths.funeralOrder))),
  );

  @override
  Future<FuneralOrder> saveOrder(
    String areaId,
    Map<VendorKind, String> picks, {
    FuneralPreferences? preferences,
  }) async => FuneralOrder.fromJson(
    _obj(
      await _guard(
        () => api.put(ApiPaths.funeralOrder, {
          'areaId': areaId,
          'picks': picks.map((k, v) => MapEntry(k.name, v)),
          'preferences': ?preferences?.toJson(),
        }),
      ),
    ),
  );

  @override
  Future<FuneralOrder> confirmOrder() async => FuneralOrder.fromJson(
    _obj(await _guard(() => api.post(ApiPaths.funeralConfirm))),
  );

  @override
  Future<PaymentSession> startPayment(PaymentMethod method) async =>
      PaymentSession.fromJson(
        _obj(
          await _guard(
            () => api.post(ApiPaths.payments, {'method': method.code}),
          ),
        ),
      );

  @override
  Future<FuneralOrder> refreshPayment(String ref) async =>
      FuneralOrder.fromJson(
        _obj(await _guard(() => api.get(ApiPaths.payment(ref)))),
      );

  // ----------------------------------------------------------------- therapy

  @override
  Future<List<Hospital>> listHospitals() async =>
      _list(await _guard(() => api.get(ApiPaths.hospitals)), Hospital.fromJson);

  @override
  Future<List<Therapist>> searchTherapists(TherapyNeed need) async => _list(
    await _guard(
      () => api.get(
        ApiPaths.therapists,
        query: {
          'hospital': need.hospitalId,
          'age': '${need.recipientAge}',
          'maxKm': '${need.maxKm}',
          'language': need.language,
          'grief': '${need.grief}',
        },
      ),
    ),
    Therapist.fromJson,
  );

  @override
  Future<Therapist?> getTherapist(String id) async => Therapist.fromJson(
    _obj(await _guard(() => api.get(ApiPaths.therapist(id)))),
  );

  @override
  Future<List<TherapyPlan>> listTherapyPlans() async => _list(
    await _guard(() => api.get(ApiPaths.therapyPlans)),
    TherapyPlan.fromJson,
  );

  @override
  Future<TherapyPlan> createTherapyPlan({
    required String therapistId,
    required TherapyNeed need,
    required int sessions,
    required TherapyMode mode,
    List<DateTime> dates = const [],
  }) async => TherapyPlan.fromJson(
    _obj(
      await _guard(
        () => api.post(ApiPaths.therapyPlans, {
          'therapistId': therapistId,
          'need': need.toJson(),
          'sessions': sessions,
          'mode': mode.code,
          'dates': dates.map((d) => d.toUtc().toIso8601String()).toList(),
        }),
      ),
    ),
  );

  @override
  Future<TherapyPlan> confirmTherapyPlan(String planId) async =>
      TherapyPlan.fromJson(
        _obj(await _guard(() => api.post(ApiPaths.therapyConfirm(planId)))),
      );

  @override
  Future<PaymentSession> startTherapyPayment(
    String planId,
    PaymentMethod method,
  ) async => PaymentSession.fromJson(
    _obj(
      await _guard(
        () =>
            api.post(ApiPaths.therapyPayments(planId), {'method': method.code}),
      ),
    ),
  );

  @override
  Future<TherapyPlan> refreshTherapyPayment(String ref) async =>
      TherapyPlan.fromJson(
        _obj(await _guard(() => api.get(ApiPaths.therapyPayment(ref)))),
      );

  // ------------------------------------------------------------------- vault

  @override
  Future<List<VaultFile>> listFiles() async =>
      _list(await _guard(() => api.get(ApiPaths.files)), VaultFile.fromJson);

  @override
  Future<VaultFile> uploadFile(
    String name,
    List<int> bytes, {
    String category = 'other',
    String release = 'after_passing',
  }) async => VaultFile.fromJson(
    _obj(
      await _guard(
        () => api.upload(
          ApiPaths.files,
          name,
          bytes,
          fields: {'category': category, 'release': release},
        ),
      ),
    ),
  );

  @override
  Future<List<int>> downloadFile(String fileId) async {
    try {
      return await api.getBytes(ApiPaths.fileContent(fileId));
    } on ApiException catch (e) {
      if (e.statusCode == 403) throw const PermissionDeniedException();
      rethrow;
    }
  }

  @override
  Future<void> deleteFile(String fileId) =>
      _guard(() => api.delete(ApiPaths.file(fileId)));

  @override
  Future<List<VaultItem>> listItems() async =>
      _list(await _guard(() => api.get(ApiPaths.vault)), VaultItem.fromJson);

  @override
  Future<VaultItem> saveItem(String? id, VaultItem item) async =>
      VaultItem.fromJson(
        _obj(
          await _guard(
            () => id == null
                ? api.post(ApiPaths.vault, item.toJson())
                : api.put(ApiPaths.vaultItem(id), item.toJson()),
          ),
        ),
      );

  @override
  Future<void> deleteItem(String id) =>
      _guard(() => api.delete(ApiPaths.vaultItem(id)));

  @override
  Future<List<LastMessage>> listMessages() async => _list(
    await _guard(() => api.get(ApiPaths.messages)),
    LastMessage.fromJson,
  );

  @override
  Future<LastMessage> saveMessage(
    String? id,
    String recipients,
    String body, {
    List<String> recipientMemberIds = const [],
    String deliver = 'after_passing',
    DateTime? deliverOn,
  }) async {
    final payload = {
      'recipients': recipients,
      'body': body,
      'recipientMemberIds': recipientMemberIds,
      'deliver': deliver,
      'deliverOn': ?deliverOn?.toUtc().toIso8601String(),
    };
    return LastMessage.fromJson(
      _obj(
        await _guard(
          () => id == null
              ? api.post(ApiPaths.messages, payload)
              : api.put(ApiPaths.message(id), payload),
        ),
      ),
    );
  }

  @override
  Future<void> deleteMessage(String id) =>
      _guard(() => api.delete(ApiPaths.message(id)));

  // ------------------------------------------------------------------ family

  @override
  Future<List<FamilyMember>> listMembers() async => _list(
    await _guard(() => api.get(ApiPaths.family)),
    FamilyMember.fromJson,
  );

  @override
  Future<FamilyMember> invite(
    String name,
    String relation, {
    String role = 'member',
    Set<String>? permissions,
  }) async => FamilyMember.fromJson(
    _obj(
      await _guard(
        () => api.post(ApiPaths.family, {
          'name': name,
          'relation': relation,
          'role': role,
          'permissions': ?permissions?.toList(),
        }),
      ),
    ),
  );

  @override
  Future<FamilyMember> updateMember(
    String id, {
    String? role,
    Set<String>? permissions,
  }) async => FamilyMember.fromJson(
    _obj(
      await _guard(
        () => api.patch(ApiPaths.member(id), {
          'role': ?role,
          'permissions': ?permissions?.toList(),
        }),
      ),
    ),
  );

  @override
  Future<FamilyView> familyView() async => FamilyView.fromJson(
    _obj(await _guard(() => api.get(ApiPaths.familyView))),
  );

  // ------------------------------------------------------------------ config

  @override
  Future<bool> paymentsEnabled() async =>
      _obj(await _guard(() => api.get(ApiPaths.config)))['paymentsEnabled']
          as bool? ??
      false;

  // ---------------------------------------------------------------- services

  @override
  Future<ServiceRequest> request(
    ServiceKind kind, {
    String? note,
    bool urgent = false,
  }) async => ServiceRequest.fromJson(
    _obj(
      await _guard(
        () => api.post(ApiPaths.serviceRequests, {
          'kind': kind.name,
          'note': ?note,
          'urgent': urgent,
        }),
      ),
    ),
  );

  // -------------------------------------------------------------------- care

  @override
  Future<List<CareTask>> listTasks() async =>
      _list(await _guard(() => api.get(ApiPaths.tasks)), CareTask.fromJson);

  @override
  Future<CareTask> addTask({
    required String title,
    String detail = '',
    String category = 'other',
    String? assignee,
    DateTime? dueOn,
  }) async => CareTask.fromJson(
    _obj(
      await _guard(
        () => api.post(ApiPaths.tasks, {
          'title': title,
          'detail': detail,
          'category': category,
          'assignee': ?assignee,
          'dueOn': ?dueOn?.toUtc().toIso8601String(),
        }),
      ),
    ),
  );

  @override
  Future<CareTask> updateTask(
    String id, {
    String? status,
    String? assignee,
    bool clearAssignee = false,
    DateTime? dueOn,
  }) async => CareTask.fromJson(
    _obj(
      await _guard(
        () => api.patch(ApiPaths.task(id), {
          'status': ?status,
          'assignee': ?assignee,
          'clearAssignee': clearAssignee,
          'dueOn': ?dueOn?.toUtc().toIso8601String(),
        }),
      ),
    ),
  );

  @override
  Future<void> deleteTask(String id) =>
      _guard(() => api.delete(ApiPaths.task(id)));

  @override
  Future<int> addAfterLossChecklist() async =>
      _obj(await _guard(() => api.post(ApiPaths.afterLoss)))['added'] as int;

  @override
  Future<List<ActivityItem>> activity() async => _list(
    await _guard(() => api.get(ApiPaths.activity)),
    ActivityItem.fromJson,
  );

  @override
  Future<Wishes> draftWishes(List<Map<String, dynamic>> transcript) async =>
      Wishes.fromJson(
        _obj(
          await _guard(
            () => api.post(ApiPaths.wishesDraft, {'messages': transcript}),
          ),
        ),
      );

  @override
  Future<Wishes> approveWishes(Wishes wishes) async => Wishes.fromJson(
    _obj(await _guard(() => api.put(ApiPaths.wishes, wishes.toJson()))),
  );

  @override
  Future<Wishes> wishes() async =>
      Wishes.fromJson(_obj(await _guard(() => api.get(ApiPaths.wishes))));

  @override
  Future<String> brief() async =>
      _obj(await _guard(() => api.get(ApiPaths.brief)))['brief'] as String;

  @override
  Future<Memorial> memorial() async =>
      Memorial.fromJson(_obj(await _guard(() => api.get(ApiPaths.memorial))));

  @override
  Future<Memorial> saveMemorial(
    String title,
    String story,
    bool published,
  ) async => Memorial.fromJson(
    _obj(
      await _guard(
        () => api.put(ApiPaths.memorial, {
          'title': title,
          'story': story,
          'published': published,
        }),
      ),
    ),
  );

  @override
  Future<void> addMemory(String text) =>
      _guard(() => api.post(ApiPaths.memories, {'text': text}));

  @override
  Future<void> removeMemory(String id) =>
      _guard(() => api.delete(ApiPaths.memory(id)));

  @override
  Future<List<ReleasedMessage>> messagesForMe() async => _list(
    await _guard(() => api.get(ApiPaths.legacyMessages)),
    ReleasedMessage.fromJson,
  );
}
