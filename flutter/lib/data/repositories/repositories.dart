import '../models/account.dart';
import '../models/care.dart';
import '../models/insurance.dart';
import '../models/chat.dart';
import '../models/funeral.dart';
import '../models/preparation.dart';
import '../models/therapy.dart';
import '../models/vault.dart';

/// The signed-in account may not do this (e.g. a family member opening the
/// patient's documents). FastAPI answers 403, which is mapped to this.
class PermissionDeniedException implements Exception {
  const PermissionDeniedException();

  @override
  String toString() => 'PermissionDenied';
}

/// The action gives someone more of a person's records, or exports them;
/// the server wants the password again first.
class ReauthRequiredException implements Exception {
  const ReauthRequiredException();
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

  /// The signed-in account as the server knows it now.
  Future<Account> me();

  /// Emails a reset code (silently does nothing for an unknown email).
  Future<void> requestResetCode(String email);
  Future<void> resetWithCode(String email, String code, String newPassword);
  Future<void> verifyEmail(String code);
  Future<void> resendVerification();
  Future<List<Consent>> consents();
  Future<List<Consent>> setConsent(String kind, bool granted);

  /// Everything Mitr keeps about me, as JSON text.
  Future<String> exportData();

  /// The password again, for a short-lived token high-impact actions need.
  Future<String> reauth(String password);
  Future<void> deleteAccount(String password);
  Future<void> signOutEverywhere();

  /// Who an invitation code belongs to, before the family member signs up.
  Future<InviteInfo> checkInvite(String code);
}

/// Adaptive "prepare for when I am gone" questions. The backend picks each
/// question from the earlier answers (RAG) and builds the final plan. Works
/// before sign-up, so it is stateless: the whole answer path goes each time.
abstract class PreparationRepository {
  Future<PrepStep> next(List<PrepAnswer> answers);
}

/// The conversation that replaces the onboarding questions. Stateless: the
/// app sends the whole conversation and the newest input, the backend
/// (FastAPI + InterSystems IRIS) returns it with Mitr's next messages.
/// Works before sign-up.
abstract class ChatRepository {
  Future<ChatState> send(ChatState state, ChatInput input);
}

/// The signed-in patient's plan. Family members are refused.
abstract class PlanRepository {
  Future<CarePlan?> getPlan();

  /// Builds the plan from [answers] and replaces the current one (sign-up
  /// already does this; renewing calls it again).
  Future<CarePlan> savePlan(List<PrepAnswer> answers);
  Future<CarePlan> setItemDone(String itemId, bool done);
  Future<LivingWillState> livingWill();

  /// Records that the person went to the official e-Living Will site.
  Future<LivingWillState> openedLivingWill();
}

abstract class FuneralRepository {
  Future<List<ServiceArea>> listAreas();

  /// Every vendor, nearest to [areaId] first; with [prefs], places of
  /// worship of another faith are left out and the best fits come first.
  Future<List<Vendor>> listVendors(String areaId, {FuneralPreferences? prefs});

  /// The cheapest fitting shop per kind, for a low budget.
  Future<Map<VendorKind, String>> suggestPackage(
    String areaId,
    FuneralPreferences prefs,
  );
  Future<FuneralOrder> getOrder();

  /// Saves the picks; [preferences] null keeps the saved ones.
  Future<FuneralOrder> saveOrder(
    String areaId,
    Map<VendorKind, String> picks, {
    FuneralPreferences? preferences,
  });

  /// With payments off: locks the order; the team calls about payment.
  Future<FuneralOrder> confirmOrder();

  /// Opens a 2C2P payment for the current order total.
  Future<PaymentSession> startPayment(PaymentMethod method);

  /// Reads the order again after 2C2P returns; paid once the backend got
  /// 2C2P's callback.
  Future<FuneralOrder> refreshPayment(String ref);
}

/// Licensed therapists for the people the patient leaves behind, booked now
/// or held until the family reports the passing.
abstract class TherapyRepository {
  Future<List<Hospital>> listHospitals();

  /// Therapists for [need]'s age group and language within [TherapyNeed.maxKm]
  /// of the hospital, grief specialists first, then nearest.
  Future<List<Therapist>> searchTherapists(TherapyNeed need);
  Future<Therapist?> getTherapist(String id);
  Future<List<TherapyPlan>> listTherapyPlans();
  Future<TherapyPlan> createTherapyPlan({
    required String therapistId,
    required TherapyNeed need,
    required int sessions,
    required TherapyMode mode,
    List<DateTime> dates = const [],
  });

  /// With payments off: books the sessions; the team calls about payment.
  Future<TherapyPlan> confirmTherapyPlan(String planId);
  Future<PaymentSession> startTherapyPayment(
    String planId,
    PaymentMethod method,
  );
  Future<TherapyPlan> refreshTherapyPayment(String ref);
}

/// LifeVault: documents, the inventory of policies and accounts, and last
/// messages. Family members see what the patient shared, once released.
abstract class VaultRepository {
  Future<List<VaultFile>> listFiles();
  Future<VaultFile> uploadFile(
    String name,
    List<int> bytes, {
    String category = 'other',
    String release = 'after_passing',
  });
  Future<List<int>> downloadFile(String fileId);
  Future<VaultFile> shareFile(
    String fileId,
    String audience, {
    List<String> sharedWith = const [],
  });
  Future<void> deleteFile(String fileId);
  Future<List<VaultItem>> listItems();

  /// Creates when [id] is null.
  Future<VaultItem> saveItem(String? id, VaultItem item);
  Future<void> deleteItem(String id);
  Future<List<LastMessage>> listMessages();

  /// Creates when [id] is null.
  Future<LastMessage> saveMessage(
    String? id,
    String recipients,
    String body, {
    List<String> recipientMemberIds = const [],
    String deliver = 'after_passing',
    DateTime? deliverOn,
  });
  Future<void> deleteMessage(String id);
}

/// The Family Command Center, the AI care coordinator, and remembrance.
abstract class CareRepository {
  /// Ask Mitr: an answer from the reviewed library, with its sources.
  Future<AssistantTurn> askAssistant(String question);
  Future<Article> article(String id);

  /// Hands the question to the Mitr team.
  Future<void> escalate(String question);

  Future<List<CareTask>> listTasks();
  Future<CareTask> addTask({
    required String title,
    String detail = '',
    String category = 'other',
    String? assignee,
    DateTime? dueOn,
    String place = '',
    int helpersNeeded = 1,
  });
  Future<CareTask> updateTask(
    String id, {
    String? status,
    String? assignee,
    bool clearAssignee = false,
    DateTime? dueOn,
    String? place,
    int? helpersNeeded,
  });
  Future<void> deleteTask(String id);

  /// Takes on an open task; a 409 when someone else already has it.
  Future<CareTask> claimTask(String id);

  /// Gives back a task you took on.
  Future<CareTask> releaseTask(String id);

  /// Adds the after-loss checklist; returns how many tasks were new.
  Future<int> addAfterLossChecklist();
  Future<List<ActivityItem>> activity();

  /// A draft from the conversation, for the patient to edit and approve.
  Future<Wishes> draftWishes(List<Map<String, dynamic>> transcript);
  Future<Wishes> approveWishes(Wishes wishes);
  Future<Wishes> wishes();

  /// What to do next, written for whoever asks.
  Future<String> brief();
  Future<Memorial> memorial();
  Future<Memorial> saveMemorial(String title, String story, bool published);
  Future<void> addMemory(String text);
  Future<void> removeMemory(String id);
  Future<List<ReleasedMessage>> messagesForMe();

  Future<({int unread, List<AppNotification> items})> notifications();

  /// Marks [ids] read, or everything when empty.
  Future<void> markNotificationsRead([List<String> ids]);
}

abstract class FamilyRepository {
  /// The circle of whoever the app is looking at; with [own], mine.
  Future<List<FamilyMember>> listMembers({bool own = false});
  Future<FamilyMember> invite(
    String name,
    String relation, {
    String role = 'member',
    Set<String>? permissions,
  });

  /// A fresh code for someone who has not joined; the old one stops working.
  Future<FamilyMember> newInviteCode(String id);

  /// Withdraws an invitation nobody has used; its code stops working.
  Future<void> revokeInvite(String id);

  /// The patient names the coordinator and decides who sees what.
  Future<FamilyMember> updateMember(
    String id, {
    String? role,
    Set<String>? permissions,
  });

  /// The family member's own view of the plan.
  Future<FamilyView> familyView();
}

abstract class ServiceRepository {
  /// Asks the team to call about [kind]. A family member may only send
  /// [ServiceKind.passing].
  Future<ServiceRequest> request(
    ServiceKind kind, {
    String? note,
    bool urgent = false,
  });

  /// Owner only: whether someone reported the caller's passing.
  Future<PassingReport> passingReport();

  /// Owner only: says a report not yet verified was a mistake.
  Future<PassingReport> withdrawPassingReport();

  /// The person, or someone in their circle, says a verified passing is
  /// wrong. Staff check again; nothing more is released meanwhile.
  Future<PassingReport> disputePassing(String note);
}

/// The insurance vault: the person's policies and beneficiaries.
abstract class InsuranceRepository {
  Future<List<Insurer>> insurers();
  Future<List<Policy>> listPolicies();

  /// Adds when [id] is null.
  Future<Policy> savePolicy(String? id, Policy policy);
  Future<void> deletePolicy(String id);

  /// The Individual dashboard, always for the signed-in person.
  Future<ProtectionSummary> summary();

  Future<ProtectionAnalysis> analysis();
  Future<ProtectionAnalysis> saveGoals(List<ProtectionGoal> goals);

  /// Asks the Mitr team to connect me with a licensed professional.
  Future<void> askReferral();

  Future<List<Product>> products();
  Future<List<Inquiry>> inquiries();

  /// For a loved one, [forPersonId]; for myself, [consent] must be true.
  Future<Inquiry> ask(
    String productId, {
    String kind = 'consultation',
    String? forPersonId,
    bool consent = false,
  });
  Future<Inquiry> answerConsent(String inquiryId, bool agree);
  Future<Inquiry> withdrawInquiry(String inquiryId);

  Future<List<ClaimCase>> listClaims();
  Future<ClaimCase> startClaim(String policyId, String kind);
  Future<ClaimCase> updateClaim(String id, {String? status, String? notes});

  /// Puts the claim on the Mitr team's list.
  Future<ClaimCase> askClaimHelp(String id);

  /// Everyone who shares with me, and what of their cover I may see.
  Future<List<FamilyProtection>> familyProtection();
}

/// What the server offers this app.
abstract class ConfigRepository {
  /// Off: orders and bookings are confirmed and paid by arrangement.
  Future<bool> paymentsEnabled();
}

/// Bundle handed to the UI.
class AppRepositories {
  const AppRepositories({
    required this.auth,
    required this.preparation,
    required this.chat,
    required this.plan,
    required this.funeral,
    required this.therapy,
    required this.vault,
    required this.family,
    required this.services,
    required this.config,
    required this.care,
    required this.insurance,
  });

  final AuthRepository auth;
  final PreparationRepository preparation;
  final ChatRepository chat;
  final PlanRepository plan;
  final FuneralRepository funeral;
  final TherapyRepository therapy;
  final VaultRepository vault;
  final FamilyRepository family;
  final ServiceRepository services;
  final ConfigRepository config;
  final CareRepository care;
  final InsuranceRepository insurance;
}
