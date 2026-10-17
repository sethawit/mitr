import '../../core/network/api_client.dart';
import '../../core/network/api_paths.dart';
import '../models/account.dart';
import '../models/funeral.dart';
import '../models/preparation.dart';
import '../models/vault.dart';
import '../repositories/repositories.dart';

/// FastAPI-backed implementation. Paths come from [ApiPaths]; field names
/// follow the PROPOSED contract in the README. Add a mapping layer here if
/// the teammate's responses differ. The server decides access from the
/// bearer token.
class RemoteRepository
    implements
        AuthRepository,
        PreparationRepository,
        PlanRepository,
        FuneralRepository,
        VaultRepository,
        FamilyRepository,
        ServiceRepository,
        DemoRepository {
  RemoteRepository(this.api);

  final ApiClient api;

  AppRepositories asBundle() => AppRepositories(
    auth: this,
    preparation: this,
    plan: this,
    funeral: this,
    vault: this,
    family: this,
    services: this,
    demo: this,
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
  Future<List<Vendor>> listVendors(String areaId) async => _list(
    await _guard(
      () => api.get(ApiPaths.funeralVendors, query: {'area': areaId}),
    ),
    Vendor.fromJson,
  );

  @override
  Future<FuneralOrder> getOrder() async => FuneralOrder.fromJson(
    _obj(await _guard(() => api.get(ApiPaths.funeralOrder))),
  );

  @override
  Future<FuneralOrder> saveOrder(
    String areaId,
    Map<VendorKind, String> picks,
  ) async => FuneralOrder.fromJson(
    _obj(
      await _guard(
        () => api.put(ApiPaths.funeralOrder, {
          'areaId': areaId,
          'picks': picks.map((k, v) => MapEntry(k.name, v)),
        }),
      ),
    ),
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

  // ------------------------------------------------------------------- vault

  @override
  Future<List<VaultFile>> listFiles() async =>
      _list(await _guard(() => api.get(ApiPaths.files)), VaultFile.fromJson);

  @override
  Future<VaultFile> uploadFile(String name, List<int> bytes) async =>
      VaultFile.fromJson(
        _obj(await _guard(() => api.upload(ApiPaths.files, name, bytes))),
      );

  @override
  Future<void> deleteFile(String fileId) =>
      _guard(() => api.delete(ApiPaths.file(fileId)));

  @override
  Future<List<LastMessage>> listMessages() async => _list(
    await _guard(() => api.get(ApiPaths.messages)),
    LastMessage.fromJson,
  );

  @override
  Future<LastMessage> saveMessage(
    String? id,
    String recipients,
    String body,
  ) async {
    final payload = {'recipients': recipients, 'body': body};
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
  Future<FamilyMember> invite(String name, String relation) async =>
      FamilyMember.fromJson(
        _obj(
          await _guard(
            () =>
                api.post(ApiPaths.family, {'name': name, 'relation': relation}),
          ),
        ),
      );

  @override
  Future<FamilyView> familyView() async => FamilyView.fromJson(
    _obj(await _guard(() => api.get(ApiPaths.familyView))),
  );

  // ---------------------------------------------------------------- services

  @override
  Future<List<ServiceRequest>> listRequests() async => _list(
    await _guard(() => api.get(ApiPaths.serviceRequests)),
    ServiceRequest.fromJson,
  );

  @override
  Future<ServiceRequest> request(ServiceKind kind, {String? note}) async =>
      ServiceRequest.fromJson(
        _obj(
          await _guard(
            () => api.post(ApiPaths.serviceRequests, {
              'kind': kind.name,
              'note': ?note,
            }),
          ),
        ),
      );

  // -------------------------------------------------------------------- demo

  @override
  Future<void> simulatePaid(String ref) =>
      _guard(() => api.post(ApiPaths.demoPaid(ref)));

  @override
  Future<void> agePlan(int years) =>
      _guard(() => api.post(ApiPaths.demoAgePlan, {'years': years}));

  @override
  Future<void> resetDemo() => _guard(() => api.post(ApiPaths.demoReset));
}
