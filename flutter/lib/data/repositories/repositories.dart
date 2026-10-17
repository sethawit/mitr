import '../models/care.dart';
import '../models/people.dart';
import '../models/preparation.dart';
import '../models/wishes.dart';

/// Thrown when the viewer has not been granted the needed sharing scope.
/// In remote mode FastAPI should answer 403, which is mapped to this.
class PermissionDeniedException implements Exception {
  const PermissionDeniedException(this.scope);
  final ShareScope? scope;

  @override
  String toString() => 'PermissionDenied(${scope?.code ?? 'role'})';
}

abstract class PatientRepository {
  Future<PatientSummary> getPatient(String patientId);
  Future<List<AccessGrant>> getAccess(String patientId);
  Future<AccessGrant> updateAccess(
    String patientId,
    String contactId,
    Set<ShareScope> scopes,
  );
  Future<AccessGrant> addContact(
    String patientId,
    String name,
    String relation,
    String? phone,
  );
}

abstract class WishesRepository {
  Future<Wish?> getWish(String patientId, DemoUser viewer);
  Future<List<Wish>> getWishHistory(String patientId);
  Future<SummaryResult> generateSummary(Map<String, String> rawAnswers);
  Future<Wish> saveWishDraft(
    String patientId,
    Map<String, String> rawAnswers,
    String summary,
    String summarySource,
  );
  Future<Wish> confirmWish(String wishId);

  Future<LivingWill> getLivingWill(String patientId, DemoUser viewer);
  Future<LivingWill> updateLivingWill(
    String patientId,
    LivingWillStatus status,
    DocumentRef? documentRef,
  );

  Future<FuneralPreference> getFuneral(String patientId, DemoUser viewer);
  Future<FuneralPreference> saveFuneral(FuneralPreference preference);
}

abstract class LegacyRepository {
  Future<List<DocumentRecord>> listDocuments(String patientId, DemoUser viewer);
  Future<DocumentRecord> addDocument(DocumentRecord record);
  Future<List<InsuranceRecord>> listInsurance(
    String patientId,
    DemoUser viewer,
  );
  Future<InsuranceRecord> addInsurance(InsuranceRecord record);
  Future<InsuranceRecord> updateInsuranceClaimStatus(
    String patientId,
    String insuranceId,
    String claimStatus,
  );
}

/// Adaptive "prepare for when I am gone" questions. The backend picks each
/// question from the earlier answers and builds the final plan.
abstract class PreparationRepository {
  /// The step to resume at, from the answers saved so far.
  Future<PrepStep> resume(String patientId);

  /// Saves the whole answer path and returns the next question or the plan.
  Future<PrepStep> next(String patientId, List<PrepAnswer> answers);
}

abstract class CareRepository {
  Future<List<CareGuideArticle>> listGuides();
  Future<GuideAnswer> askQuestion(String question);
  Future<List<FamilyTask>> listTasks(String patientId, DemoUser viewer);
  Future<FamilyTask> updateTask(
    String patientId,
    String taskId, {
    bool? isComplete,
    String? note,
  });
}

abstract class FuneralRepository {
  Future<List<FuneralOrganizer>> listOrganizers();
  Future<List<FuneralRequest>> requestsForPatient(
    String patientId,
    DemoUser viewer,
  );
  Future<List<FuneralRequest>> requestsForOrganizer(String organizerId);
  Future<FuneralRequest> createRequest(
    String patientId,
    String organizerId,
    DemoUser requester,
  );
  Future<FuneralRequest> submitQuote(String requestId, FuneralQuote quote);
  Future<FuneralRequest> updateRequestStatus(
    String requestId,
    String status,
    DemoUser actor,
  );
}

abstract class DemoRepository {
  /// SIMULATED death-verification event. Not a real notification.
  Future<PatientSummary> simulateVerifiedDeath(String patientId);
  Future<PatientSummary> clearSimulatedDeath(String patientId);
  Future<void> resetDemo();
}

/// Bundle handed to the UI; mock and remote implementations are swapped here.
class AppRepositories {
  const AppRepositories({
    required this.patients,
    required this.wishes,
    required this.legacy,
    required this.preparation,
    required this.care,
    required this.funeral,
    required this.demo,
  });

  final PatientRepository patients;
  final WishesRepository wishes;
  final LegacyRepository legacy;
  final PreparationRepository preparation;
  final CareRepository care;
  final FuneralRepository funeral;
  final DemoRepository demo;
}
