import '../../core/network/api_client.dart';
import '../../core/network/api_paths.dart';
import '../mock/templates.dart';
import '../models/care.dart';
import '../models/people.dart';
import '../models/wishes.dart';
import '../repositories/repositories.dart';

/// FastAPI-backed implementation. Paths come from [ApiPaths]; field names
/// follow the PROPOSED DTOs in CLAUDE.md section 7. Add a mapping layer here
/// if the teammate's responses differ.
///
/// The `viewer` arguments are not sent as authorization: the server decides
/// access from the bearer token and must enforce scopes itself.
class RemoteRepository
    implements
        PatientRepository,
        WishesRepository,
        LegacyRepository,
        SymptomsRepository,
        TreatmentRepository,
        CareRepository,
        ClinicRepository,
        FuneralRepository,
        DemoRepository {
  RemoteRepository(this.api);

  final ApiClient api;

  AppRepositories asBundle() => AppRepositories(
    patients: this,
    wishes: this,
    legacy: this,
    symptoms: this,
    treatment: this,
    care: this,
    clinic: this,
    funeral: this,
    demo: this,
  );

  Future<dynamic> _guard(
    Future<dynamic> Function() call, [
    ShareScope? scope,
  ]) async {
    try {
      return await call();
    } on ApiException catch (e) {
      if (e.statusCode == 403) throw PermissionDeniedException(scope);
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

  // ---------------------------------------------------------------- patients

  @override
  Future<PatientSummary> getPatient(String patientId) async =>
      PatientSummary.fromJson(
        _obj(await _guard(() => api.get(ApiPaths.patient(patientId)))),
      );

  @override
  Future<List<AccessGrant>> getAccess(String patientId) async => _list(
    await _guard(() => api.get(ApiPaths.access(patientId))),
    AccessGrant.fromJson,
  );

  @override
  Future<AccessGrant> updateAccess(
    String patientId,
    String contactId,
    Set<ShareScope> scopes,
  ) async => AccessGrant.fromJson(
    _obj(
      await _guard(
        () => api.patch(ApiPaths.access(patientId), {
          'contactId': contactId,
          'scopes': scopes.map((s) => s.code).toList(),
        }),
      ),
    ),
  );

  @override
  Future<AccessGrant> addContact(
    String patientId,
    String name,
    String relation,
    String? phone,
  ) async => AccessGrant.fromJson(
    _obj(
      await _guard(
        () => api.post(ApiPaths.access(patientId), {
          'contactName': name,
          'relation': relation,
          'phone': phone,
        }),
      ),
    ),
  );

  // ------------------------------------------------------------------ wishes

  @override
  Future<Wish?> getWish(String patientId, DemoUser viewer) async {
    final items = _list(
      await _guard(
        () => api.get(ApiPaths.wishes(patientId)),
        ShareScope.careWishes,
      ),
      Wish.fromJson,
    );
    if (items.isEmpty) return null;
    items.sort((a, b) => a.version.compareTo(b.version));
    return items.last;
  }

  @override
  Future<List<Wish>> getWishHistory(String patientId) async {
    final items = _list(
      await _guard(() => api.get(ApiPaths.wishes(patientId))),
      Wish.fromJson,
    );
    items.sort((a, b) => b.version.compareTo(a.version));
    return items;
  }

  @override
  Future<SummaryResult> generateSummary(Map<String, String> rawAnswers) async {
    try {
      final j = _obj(
        await api.post(ApiPaths.aiWishesSummary, {'rawAnswers': rawAnswers}),
      );
      return SummaryResult(j['summary'] as String? ?? '', 'ai');
    } on ApiException {
      // Endpoint optional: fall back to an explicitly labeled local template.
      return SummaryResult(templateWishSummary(rawAnswers), 'template');
    }
  }

  @override
  Future<Wish> saveWishDraft(
    String patientId,
    Map<String, String> rawAnswers,
    String summary,
    String summarySource,
  ) async => Wish.fromJson(
    _obj(
      await _guard(
        () => api.post(ApiPaths.wishes(patientId), {
          'rawAnswers': rawAnswers,
          'summary': summary,
          'summarySource': summarySource,
        }),
      ),
    ),
  );

  @override
  Future<Wish> confirmWish(String wishId) async => Wish.fromJson(
    _obj(
      await _guard(
        () => api.patch(ApiPaths.wish(wishId), {'status': 'confirmed'}),
      ),
    ),
  );

  @override
  Future<LivingWill> getLivingWill(String patientId, DemoUser viewer) async =>
      LivingWill.fromJson(
        _obj(
          await _guard(
            () => api.get(ApiPaths.livingWill(patientId)),
            ShareScope.careWishes,
          ),
        ),
      );

  @override
  Future<LivingWill> updateLivingWill(
    String patientId,
    LivingWillStatus status,
    DocumentRef? documentRef,
  ) async => LivingWill.fromJson(
    _obj(
      await _guard(
        () => api.patch(ApiPaths.livingWill(patientId), {
          'status': status.code,
          'documentRef': documentRef?.toJson(),
        }),
      ),
    ),
  );

  @override
  Future<FuneralPreference> getFuneral(
    String patientId,
    DemoUser viewer,
  ) async => FuneralPreference.fromJson(
    _obj(
      await _guard(
        () => api.get(ApiPaths.funeralPreferences(patientId)),
        ShareScope.funeralWishes,
      ),
    ),
  );

  @override
  Future<FuneralPreference> saveFuneral(FuneralPreference preference) async =>
      FuneralPreference.fromJson(
        _obj(
          await _guard(
            () => api.patch(
              ApiPaths.funeralPreferences(preference.patientId),
              preference.toJson(),
            ),
          ),
        ),
      );

  // ------------------------------------------------------------------ legacy

  @override
  Future<List<DocumentRecord>> listDocuments(
    String patientId,
    DemoUser viewer,
  ) async => _list(
    await _guard(
      () => api.get(ApiPaths.documents(patientId)),
      ShareScope.documents,
    ),
    DocumentRecord.fromJson,
  );

  @override
  Future<DocumentRecord> addDocument(DocumentRecord record) async =>
      DocumentRecord.fromJson(
        _obj(
          await _guard(
            () =>
                api.post(ApiPaths.documents(record.patientId), record.toJson()),
          ),
        ),
      );

  @override
  Future<List<InsuranceRecord>> listInsurance(
    String patientId,
    DemoUser viewer,
  ) async => _list(
    await _guard(
      () => api.get(ApiPaths.insurance(patientId)),
      ShareScope.insurance,
    ),
    InsuranceRecord.fromJson,
  );

  @override
  Future<InsuranceRecord> addInsurance(InsuranceRecord record) async =>
      InsuranceRecord.fromJson(
        _obj(
          await _guard(
            () =>
                api.post(ApiPaths.insurance(record.patientId), record.toJson()),
          ),
        ),
      );

  @override
  Future<InsuranceRecord> updateInsuranceClaimStatus(
    String patientId,
    String insuranceId,
    String claimStatus,
  ) async => InsuranceRecord.fromJson(
    _obj(
      await _guard(
        () => api.patch(ApiPaths.insuranceItem(patientId, insuranceId), {
          'claimStatus': claimStatus,
        }),
      ),
    ),
  );

  // ---------------------------------------------------------------- symptoms

  @override
  Future<List<SymptomReport>> listSymptoms(
    String patientId,
    DemoUser viewer, {
    int? days,
  }) async => _list(
    await _guard(
      () => api.get(
        ApiPaths.symptoms(patientId),
        query: days == null ? null : {'days': '$days'},
      ),
      ShareScope.symptoms,
    ),
    SymptomReport.fromJson,
  );

  @override
  Future<SymptomSubmitResult> addSymptom(SymptomReport report) async {
    final j = _obj(
      await _guard(
        () => api.post(ApiPaths.symptoms(report.patientId), report.toJson()),
      ),
    );
    // Accept either `{report, alert}` or a bare report.
    final reportJson = j['report'] is Map
        ? j['report'] as Map<String, dynamic>
        : j;
    final alertJson = j['alert'];
    return SymptomSubmitResult(
      SymptomReport.fromJson(reportJson),
      alertJson is Map<String, dynamic> ? Alert.fromJson(alertJson) : null,
    );
  }

  @override
  Future<List<CheckIn>> listCheckIns(String patientId, DemoUser viewer) async =>
      _list(
        await _guard(
          () => api.get(ApiPaths.checkIns(patientId)),
          ShareScope.symptoms,
        ),
        CheckIn.fromJson,
      );

  @override
  Future<CheckIn> addCheckIn(CheckIn checkIn) async => CheckIn.fromJson(
    _obj(
      await _guard(
        () => api.post(ApiPaths.checkIns(checkIn.patientId), checkIn.toJson()),
      ),
    ),
  );

  // --------------------------------------------------------------- treatment

  @override
  Future<List<TreatmentEvent>> getTimeline(
    String patientId,
    DemoUser viewer,
  ) async => _list(
    await _guard(
      () => api.get(ApiPaths.treatmentTimeline(patientId)),
      ShareScope.treatment,
    ),
    TreatmentEvent.fromJson,
  );

  @override
  Future<List<LabResult>> getLabs(String patientId, DemoUser viewer) async =>
      _list(
        await _guard(
          () => api.get(ApiPaths.labs(patientId)),
          ShareScope.treatment,
        ),
        LabResult.fromJson,
      );

  // -------------------------------------------------------------------- care

  @override
  Future<List<CareGuideArticle>> listGuides() async => _list(
    await _guard(() => api.get(ApiPaths.careGuides)),
    CareGuideArticle.fromJson,
  );

  @override
  Future<GuideAnswer> askQuestion(String question) async {
    try {
      return GuideAnswer.fromJson(
        _obj(
          await api.post(ApiPaths.aiCareGuideAnswer, {'question': question}),
        ),
      );
    } on ApiException {
      return const GuideAnswer(
        text:
            'ระบบตอบคำถามยังไม่พร้อม กรุณาสอบถามทีมรักษาของคุณ (Please ask your care team.)',
      );
    }
  }

  @override
  Future<List<FamilyTask>> listTasks(String patientId, DemoUser viewer) async =>
      _list(
        await _guard(() => api.get(ApiPaths.tasks(patientId))),
        FamilyTask.fromJson,
      );

  @override
  Future<FamilyTask> updateTask(
    String patientId,
    String taskId, {
    bool? isComplete,
    String? note,
  }) async => FamilyTask.fromJson(
    _obj(
      await _guard(
        () => api.patch(ApiPaths.task(patientId, taskId), {
          'isComplete': ?isComplete,
          'note': ?note,
        }),
      ),
    ),
  );

  // ------------------------------------------------------------------ clinic

  @override
  Future<List<RosterItem>> roster() async => _list(
    await _guard(() => api.get(ApiPaths.clinicPatients)),
    RosterItem.fromJson,
  );

  @override
  Future<List<Alert>> listAlerts({String? patientId}) async => _list(
    await _guard(
      () => api.get(
        ApiPaths.clinicAlerts,
        query: patientId == null ? null : {'patientId': patientId},
      ),
    ),
    Alert.fromJson,
  );

  @override
  Future<Alert> updateAlert(
    String alertId, {
    String? status,
    String? ownerId,
    String? followUpNote,
  }) async => Alert.fromJson(
    _obj(
      await _guard(
        () => api.patch(ApiPaths.clinicAlert(alertId), {
          'status': ?status,
          'ownerId': ?ownerId,
          'followUpNote': ?followUpNote,
        }),
      ),
    ),
  );

  @override
  Future<List<NursingNote>> listNotes(String patientId) async => _list(
    await _guard(() => api.get(ApiPaths.nursingNotes(patientId))),
    NursingNote.fromJson,
  );

  @override
  Future<NursingNote> createDraftNote(
    String patientId,
    String authorId,
    List<String> sourceReportIds,
  ) async => NursingNote.fromJson(
    _obj(
      await _guard(
        () => api.post(ApiPaths.nursingNotes(patientId), {
          'authorId': authorId,
          'sourceIds': sourceReportIds,
        }),
      ),
    ),
  );

  @override
  Future<NursingNote> updateNote(NursingNote note) async =>
      NursingNote.fromJson(
        _obj(
          await _guard(
            () => api.patch(ApiPaths.nursingNote(note.id), note.toJson()),
          ),
        ),
      );

  @override
  Future<NursingNote> signNote(String noteId) async => NursingNote.fromJson(
    _obj(
      await _guard(
        () =>
            api.patch(ApiPaths.nursingNote(noteId), {'status': 'signed_demo'}),
      ),
    ),
  );

  @override
  Future<NursingNote> addAddendum(String noteId, String text) async =>
      NursingNote.fromJson(
        _obj(
          await _guard(
            () => api.patch(ApiPaths.nursingNote(noteId), {'addendum': text}),
          ),
        ),
      );

  @override
  Future<VisitSummary> visitSummary(String patientId, {int days = 90}) async =>
      VisitSummary.fromJson(
        _obj(
          await _guard(
            () => api.get(
              ApiPaths.visitSummary(patientId),
              query: {'days': '$days'},
            ),
          ),
        ),
      );

  // ----------------------------------------------------------------- funeral

  @override
  Future<List<FuneralOrganizer>> listOrganizers() async => _list(
    await _guard(() => api.get(ApiPaths.funeralOrganizers)),
    FuneralOrganizer.fromJson,
  );

  @override
  Future<List<FuneralRequest>> requestsForPatient(
    String patientId,
    DemoUser viewer,
  ) async => _list(
    await _guard(
      () => api.get(ApiPaths.funeralRequests, query: {'patientId': patientId}),
      ShareScope.funeralWishes,
    ),
    FuneralRequest.fromJson,
  );

  @override
  Future<List<FuneralRequest>> requestsForOrganizer(String organizerId) async =>
      _list(
        await _guard(
          () => api.get(
            ApiPaths.funeralRequests,
            query: {'organizerId': organizerId},
          ),
        ),
        FuneralRequest.fromJson,
      );

  @override
  Future<FuneralRequest> createRequest(
    String patientId,
    String organizerId,
    DemoUser requester,
  ) async => FuneralRequest.fromJson(
    _obj(
      await _guard(
        () => api.post(ApiPaths.funeralRequests, {
          'patientId': patientId,
          'organizerId': organizerId,
        }),
        ShareScope.funeralWishes,
      ),
    ),
  );

  @override
  Future<FuneralRequest> submitQuote(
    String requestId,
    FuneralQuote quote,
  ) async => FuneralRequest.fromJson(
    _obj(
      await _guard(
        () => api.post(ApiPaths.funeralQuotes(requestId), quote.toJson()),
      ),
    ),
  );

  @override
  Future<FuneralRequest> updateRequestStatus(
    String requestId,
    String status,
    DemoUser actor,
  ) async => FuneralRequest.fromJson(
    _obj(
      await _guard(
        () => api.patch(ApiPaths.funeralRequest(requestId), {'status': status}),
      ),
    ),
  );

  // -------------------------------------------------------------------- demo

  @override
  Future<PatientSummary> simulateVerifiedDeath(String patientId) async =>
      PatientSummary.fromJson(
        _obj(await _guard(() => api.post(ApiPaths.verifyDeath(patientId)))),
      );

  @override
  Future<PatientSummary> clearSimulatedDeath(String patientId) async =>
      throw ApiException(
        'ยังไม่มี endpoint สำหรับยกเลิกเหตุการณ์จำลองในโหมด remote',
      );

  @override
  Future<void> resetDemo() async => _guard(() => api.post(ApiPaths.demoReset));
}
