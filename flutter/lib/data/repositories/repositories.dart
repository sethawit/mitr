import '../models/account.dart';
import '../models/funeral.dart';
import '../models/preparation.dart';
import '../models/vault.dart';

/// The signed-in account may not do this (e.g. a family member opening the
/// patient's documents). FastAPI answers 403, which is mapped to this.
class PermissionDeniedException implements Exception {
  const PermissionDeniedException();

  @override
  String toString() => 'PermissionDenied';
}

/// A sign-in, sign-up or reset failed for a reason the user can fix.
class AuthException implements Exception {
  const AuthException(this.code);

  /// `email_taken`, `wrong_credentials`, `unknown_email`, `wrong_answer`,
  /// `invalid_invite`.
  final String code;

  @override
  String toString() => 'AuthException($code)';
}

abstract class AuthRepository {
  Future<AuthSession> signUp(SignUpRequest request);
  Future<AuthSession> signIn(String email, String password);

  /// First step of a reset: which question this email chose.
  Future<SecurityQuestion> securityQuestion(String email);
  Future<void> resetPassword(String email, String answer, String newPassword);

  /// Who an invitation code belongs to, before the family member signs up.
  Future<InviteInfo> checkInvite(String code);
}

/// Adaptive "prepare for when I am gone" questions. The backend picks each
/// question from the earlier answers (RAG) and builds the final plan. Works
/// before sign-up, so it is stateless: the whole answer path goes each time.
abstract class PreparationRepository {
  Future<PrepStep> next(List<PrepAnswer> answers);
}

/// The signed-in patient's plan. Family members are refused.
abstract class PlanRepository {
  Future<CarePlan?> getPlan();

  /// Builds the plan from [answers] and replaces the current one (sign-up
  /// already does this; renewing calls it again).
  Future<CarePlan> savePlan(List<PrepAnswer> answers);
  Future<CarePlan> setItemDone(String itemId, bool done);
}

abstract class FuneralRepository {
  Future<List<ServiceArea>> listAreas();

  /// Every vendor, nearest to [areaId] first.
  Future<List<Vendor>> listVendors(String areaId);
  Future<FuneralOrder> getOrder();
  Future<FuneralOrder> saveOrder(String areaId, Map<VendorKind, String> picks);

  /// Opens a 2C2P payment for the current order total.
  Future<PaymentSession> startPayment(PaymentMethod method);

  /// Reads the order again after 2C2P returns; paid once the backend got
  /// 2C2P's callback.
  Future<FuneralOrder> refreshPayment(String ref);
}

abstract class VaultRepository {
  Future<List<VaultFile>> listFiles();
  Future<VaultFile> uploadFile(String name, List<int> bytes);
  Future<void> deleteFile(String fileId);
  Future<List<LastMessage>> listMessages();

  /// Creates when [id] is null.
  Future<LastMessage> saveMessage(String? id, String recipients, String body);
  Future<void> deleteMessage(String id);
}

abstract class FamilyRepository {
  Future<List<FamilyMember>> listMembers();
  Future<FamilyMember> invite(String name, String relation);

  /// The family member's own view of the plan.
  Future<FamilyView> familyView();
}

abstract class ServiceRepository {
  Future<List<ServiceRequest>> listRequests();

  /// Asks the team to call about [kind]. A family member may only send
  /// [ServiceKind.passing].
  Future<ServiceRequest> request(ServiceKind kind, {String? note});
}

/// DEMO controls; not part of the product.
abstract class DemoRepository {
  /// Simulates 2C2P confirming [ref].
  Future<void> simulatePaid(String ref);

  /// Moves the plan date back so the 5-year review shows.
  Future<void> agePlan(int years);
  Future<void> resetDemo();
}

/// Bundle handed to the UI; mock and remote implementations are swapped here.
class AppRepositories {
  const AppRepositories({
    required this.auth,
    required this.preparation,
    required this.plan,
    required this.funeral,
    required this.vault,
    required this.family,
    required this.services,
    required this.demo,
  });

  final AuthRepository auth;
  final PreparationRepository preparation;
  final PlanRepository plan;
  final FuneralRepository funeral;
  final VaultRepository vault;
  final FamilyRepository family;
  final ServiceRepository services;
  final DemoRepository demo;
}
