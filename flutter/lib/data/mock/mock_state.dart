import '../models/account.dart';
import '../models/funeral.dart';
import '../models/preparation.dart';
import '../models/therapy.dart';
import '../models/vault.dart';

/// An account plus its DEMO credentials (hashed, see `demoHash`).
class MockAccount {
  const MockAccount({
    required this.account,
    required this.passwordHash,
    required this.question,
    required this.answerHash,
  });

  final Account account;
  final String passwordHash;
  final SecurityQuestion question;
  final String answerHash;

  MockAccount withPassword(String hash) => MockAccount(
    account: account,
    passwordHash: hash,
    question: question,
    answerHash: answerHash,
  );

  factory MockAccount.fromJson(Map<String, dynamic> j) => MockAccount(
    account: Account.fromJson(j['account'] as Map<String, dynamic>),
    passwordHash: j['passwordHash'] as String,
    question: SecurityQuestion.fromCode(j['question'] as String?),
    answerHash: j['answerHash'] as String,
  );

  Map<String, dynamic> toJson() => {
    'account': account.toJson(),
    'passwordHash': passwordHash,
    'question': question.code,
    'answerHash': answerHash,
  };
}

/// A 2C2P payment the mock opened.
class MockPayment {
  const MockPayment({
    required this.patientId,
    required this.method,
    required this.amount,
    this.therapyPlanId,
  });

  final String patientId;
  final PaymentMethod method;
  final double amount;

  /// Set when the payment is for therapy sessions, not the funeral.
  final String? therapyPlanId;

  factory MockPayment.fromJson(Map<String, dynamic> j) => MockPayment(
    patientId: j['patientId'] as String,
    method:
        PaymentMethod.fromCode(j['method'] as String?) ?? PaymentMethod.card,
    amount: (j['amount'] as num).toDouble(),
    therapyPlanId: j['therapyPlanId'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'patientId': patientId,
    'method': method.code,
    'amount': amount,
    'therapyPlanId': therapyPlanId,
  };
}

/// Whole fictional demo dataset. Serialized as one JSON blob into
/// shared_preferences. NOT secure storage — never store real records here.
class MockState {
  MockState({
    required this.accounts,
    required this.members,
    required this.plans,
    required this.orders,
    required this.areas,
    required this.vendors,
    required this.files,
    required this.messages,
    required this.requests,
    required this.payments,
    required this.hospitals,
    required this.therapists,
    required this.therapyPlans,
    required this.counter,
  });

  final List<MockAccount> accounts;
  final List<FamilyMember> members;

  /// Per patient. Items are rebuilt from the answers on read, in the reader's
  /// language.
  final Map<String, CarePlan> plans;
  final Map<String, FuneralOrder> orders;
  final List<ServiceArea> areas;
  final List<Vendor> vendors;

  /// Per patient.
  final Map<String, List<VaultFile>> files;
  final Map<String, List<LastMessage>> messages;
  final List<ServiceRequest> requests;
  final Map<String, MockPayment> payments;
  final List<Hospital> hospitals;
  final List<Therapist> therapists;
  final List<TherapyPlan> therapyPlans;
  int counter;

  String nextId(String prefix) {
    counter++;
    return '$prefix-${counter.toString().padLeft(4, '0')}';
  }

  Map<String, dynamic> toJson() => {
    'accounts': accounts.map((e) => e.toJson()).toList(),
    'members': members.map((e) => e.toJson()).toList(),
    'plans': plans.map((k, v) => MapEntry(k, v.toJson())),
    'orders': orders.map((k, v) => MapEntry(k, v.toJson())),
    'areas': areas.map((e) => e.toJson()).toList(),
    'vendors': vendors.map((e) => e.toJson()).toList(),
    'files': files.map(
      (k, v) => MapEntry(k, v.map((e) => e.toJson()).toList()),
    ),
    'messages': messages.map(
      (k, v) => MapEntry(k, v.map((e) => e.toJson()).toList()),
    ),
    'requests': requests.map((e) => e.toJson()).toList(),
    'payments': payments.map((k, v) => MapEntry(k, v.toJson())),
    'hospitals': hospitals.map((e) => e.toJson()).toList(),
    'therapists': therapists.map((e) => e.toJson()).toList(),
    'therapyPlans': therapyPlans.map((e) => e.toJson()).toList(),
    'counter': counter,
  };

  factory MockState.fromJson(Map<String, dynamic> j) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) f) =>
        (j[key] as List).map((e) => f(e as Map<String, dynamic>)).toList();
    Map<String, T> map<T>(String key, T Function(Map<String, dynamic>) f) =>
        (j[key] as Map).map(
          (k, v) => MapEntry(k as String, f(v as Map<String, dynamic>)),
        );
    Map<String, List<T>> mapList<T>(
      String key,
      T Function(Map<String, dynamic>) f,
    ) => (j[key] as Map).map(
      (k, v) => MapEntry(
        k as String,
        (v as List).map((e) => f(e as Map<String, dynamic>)).toList(),
      ),
    );

    return MockState(
      accounts: list('accounts', MockAccount.fromJson),
      members: list('members', FamilyMember.fromJson),
      plans: map('plans', CarePlan.fromJson),
      orders: map('orders', FuneralOrder.fromJson),
      areas: list('areas', ServiceArea.fromJson),
      vendors: list('vendors', Vendor.fromJson),
      files: mapList('files', VaultFile.fromJson),
      messages: mapList('messages', LastMessage.fromJson),
      requests: list('requests', ServiceRequest.fromJson),
      payments: map('payments', MockPayment.fromJson),
      hospitals: list('hospitals', Hospital.fromJson),
      therapists: list('therapists', Therapist.fromJson),
      therapyPlans: list('therapyPlans', TherapyPlan.fromJson),
      counter: j['counter'] as int? ?? 1000,
    );
  }
}
