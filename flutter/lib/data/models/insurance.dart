import 'care.dart';
import 'json.dart';

/// Someone who receives a policy's benefit. Naming them gives no access.
class Beneficiary {
  const Beneficiary({
    required this.name,
    this.relationship = '',
    this.share = 0,
    this.personId,
  });

  final String name;
  final String relationship;

  /// Percent of the benefit; all of a policy's shares total at most 100.
  final int share;
  final String? personId;

  factory Beneficiary.fromJson(Map<String, dynamic> j) => Beneficiary(
    name: j['name'] as String? ?? '',
    relationship: j['relationship'] as String? ?? '',
    share: j['share'] as int? ?? 0,
    personId: j['personId'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'relationship': relationship,
    'share': share,
    'personId': personId,
  };
}

/// A picked insurer, with who to call about a claim.
class Insurer {
  const Insurer({
    required this.id,
    required this.name,
    this.claimPhone = '',
    this.claimEmail = '',
  });

  final String id;
  final String name;
  final String claimPhone;
  final String claimEmail;

  factory Insurer.fromJson(Map<String, dynamic> j) => Insurer(
    id: j['id'] as String,
    name: j['name'] as String? ?? '',
    claimPhone: j['claimPhone'] as String? ?? '',
    claimEmail: j['claimEmail'] as String? ?? '',
  );
}

const policyKinds = ['life', 'health', 'critical_illness', 'accident', 'other'];
const premiumFrequencies = ['monthly', 'quarterly', 'yearly', 'single'];

class Policy {
  const Policy({
    required this.id,
    required this.kind,
    this.insurerId,
    this.insurerName = '',
    this.claimPhone = '',
    this.claimEmail = '',
    this.product = '',
    this.number = '',
    this.insuredName = '',
    this.coverage = 0,
    this.premium = 0,
    this.frequency = 'yearly',
    this.startsOn,
    this.renewsOn,
    this.notes = '',
    this.claimInstructions = '',
    this.fileIds = const [],
    this.beneficiaries = const [],
    this.needsReview = false,
  });

  final String id;

  /// Added by an insurer through Mitr; saving it confirms it.
  final bool needsReview;

  /// One of [policyKinds].
  final String kind;
  final String? insurerId;
  final String insurerName;
  final String claimPhone;
  final String claimEmail;
  final String product;
  final String number;

  /// Empty when the owner is the insured person.
  final String insuredName;
  final int coverage;
  final int premium;

  /// One of [premiumFrequencies].
  final String frequency;
  final DateTime? startsOn;
  final DateTime? renewsOn;
  final String notes;
  final String claimInstructions;
  final List<String> fileIds;
  final List<Beneficiary> beneficiaries;

  /// What the premium costs over a year.
  int get yearlyPremium => switch (frequency) {
    'monthly' => premium * 12,
    'quarterly' => premium * 4,
    'single' => 0,
    _ => premium,
  };

  factory Policy.fromJson(Map<String, dynamic> j) {
    final contact = j['claimContact'] as Map<String, dynamic>?;
    return Policy(
      id: j['id'] as String,
      kind: j['kind'] as String? ?? 'other',
      insurerId: j['insurerId'] as String?,
      insurerName: j['insurerName'] as String? ?? '',
      claimPhone: contact?['phone'] as String? ?? '',
      claimEmail: contact?['email'] as String? ?? '',
      product: j['product'] as String? ?? '',
      number: j['number'] as String? ?? '',
      insuredName: j['insuredName'] as String? ?? '',
      coverage: j['coverage'] as int? ?? 0,
      premium: j['premium'] as int? ?? 0,
      frequency: j['frequency'] as String? ?? 'yearly',
      startsOn: parseDate(j['startsOn']),
      renewsOn: parseDate(j['renewsOn']),
      notes: j['notes'] as String? ?? '',
      claimInstructions: j['claimInstructions'] as String? ?? '',
      fileIds: [...(j['fileIds'] as List? ?? const []).cast<String>()],
      beneficiaries: [
        for (final b in j['beneficiaries'] as List? ?? const [])
          Beneficiary.fromJson(b as Map<String, dynamic>),
      ],
      needsReview: j['needsReview'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'kind': kind,
    'insurerId': insurerId,
    'insurerName': insurerName,
    'product': product,
    'number': number,
    'insuredName': insuredName,
    'coverage': coverage,
    'premium': premium,
    'frequency': frequency,
    'startsOn': startsOn?.toUtc().toIso8601String(),
    'renewsOn': renewsOn?.toUtc().toIso8601String(),
    'notes': notes,
    'claimInstructions': claimInstructions,
    'fileIds': fileIds,
    'beneficiaries': [for (final b in beneficiaries) b.toJson()],
  };
}

/// A suggested next step, already in the reader's language.
class NextStep {
  const NextStep({required this.kind, required this.text, required this.link});

  final String kind;
  final String text;

  /// Where the app goes to do it.
  final String link;

  factory NextStep.fromJson(Map<String, dynamic> j) => NextStep(
    kind: j['kind'] as String? ?? '',
    text: j['text'] as String? ?? '',
    link: j['link'] as String? ?? '/home',
  );
}

/// The Individual dashboard: where protection and planning stand.
class ProtectionSummary {
  const ProtectionSummary({
    this.policyCount = 0,
    this.lifeCover = 0,
    this.totalCover = 0,
    this.beneficiariesRecorded = 0,
    this.livingWill = 'not_started',
    this.planUnfinished = 0,
    this.openRequests = false,
    this.nextSteps = const [],
  });

  final int policyCount;
  final int lifeCover;
  final int totalCover;
  final int beneficiariesRecorded;

  /// `not_started`, `opened_official_site` or `user_reported_complete`.
  final String livingWill;
  final int planUnfinished;
  final bool openRequests;
  final List<NextStep> nextSteps;

  factory ProtectionSummary.fromJson(Map<String, dynamic> j) =>
      ProtectionSummary(
        policyCount: j['policyCount'] as int? ?? 0,
        lifeCover: j['lifeCover'] as int? ?? 0,
        totalCover: j['totalCover'] as int? ?? 0,
        beneficiariesRecorded: j['beneficiariesRecorded'] as int? ?? 0,
        livingWill: j['livingWill'] as String? ?? 'not_started',
        planUnfinished: j['planUnfinished'] as int? ?? 0,
        openRequests: j['openRequests'] as bool? ?? false,
        nextSteps: [
          for (final s in j['nextSteps'] as List? ?? const [])
            NextStep.fromJson(s as Map<String, dynamic>),
        ],
      );
}

/// One person who shares with me, and what of their protection I can see.
class FamilyProtection {
  const FamilyProtection({
    required this.personId,
    required this.name,
    required this.status,
    this.policyCount = 0,
    this.lifeCover = 0,
    this.nextRenewalName,
    this.nextRenewalOn,
  });

  final String personId;
  final String name;

  /// `not_shared`, `none_recorded` (never read as "uninsured") or `recorded`.
  final String status;
  final int policyCount;
  final int lifeCover;
  final String? nextRenewalName;
  final DateTime? nextRenewalOn;

  factory FamilyProtection.fromJson(Map<String, dynamic> j) {
    final next = j['nextRenewal'] as Map<String, dynamic>?;
    return FamilyProtection(
      personId: j['personId'] as String,
      name: j['name'] as String? ?? '',
      status: j['status'] as String? ?? 'not_shared',
      policyCount: j['policyCount'] as int? ?? 0,
      lifeCover: j['lifeCover'] as int? ?? 0,
      nextRenewalName: next?['name'] as String?,
      nextRenewalOn: parseDate(next?['on']),
    );
  }
}

const claimKinds = ['death', 'illness', 'accident', 'hospital'];
const claimStatuses = [
  'preparing',
  'submitted',
  'more_documents',
  'paid',
  'declined',
  'closed',
];

/// A claim the family is preparing; the status is what they record.
class ClaimCase {
  const ClaimCase({
    required this.id,
    required this.policyId,
    required this.policyName,
    required this.kind,
    required this.status,
    this.insurerName = '',
    this.claimPhone = '',
    this.claimEmail = '',
    this.claimInstructions = '',
    this.claimantName = '',
    this.notes = '',
    this.helpRequested = false,
    this.tasks = const [],
  });

  final String id;
  final String policyId;
  final String policyName;

  /// One of [claimKinds].
  final String kind;

  /// One of [claimStatuses].
  final String status;
  final String insurerName;
  final String claimPhone;
  final String claimEmail;
  final String claimInstructions;
  final String claimantName;
  final String notes;
  final bool helpRequested;

  /// The documents to gather, as family tasks.
  final List<CareTask> tasks;

  int get gathered => tasks.where((t) => t.isDone).length;

  factory ClaimCase.fromJson(Map<String, dynamic> j) {
    final contact = j['claimContact'] as Map<String, dynamic>?;
    return ClaimCase(
      id: j['id'] as String,
      policyId: j['policyId'] as String,
      policyName: j['policyName'] as String? ?? '',
      kind: j['kind'] as String? ?? 'death',
      status: j['status'] as String? ?? 'preparing',
      insurerName: j['insurerName'] as String? ?? '',
      claimPhone: contact?['phone'] as String? ?? '',
      claimEmail: contact?['email'] as String? ?? '',
      claimInstructions: j['claimInstructions'] as String? ?? '',
      claimantName: j['claimantName'] as String? ?? '',
      notes: j['notes'] as String? ?? '',
      helpRequested: j['helpRequested'] as bool? ?? false,
      tasks: [
        for (final t in j['tasks'] as List? ?? const [])
          CareTask.fromJson(t as Map<String, dynamic>),
      ],
    );
  }
}

/// A Demo Life Assurance product. Premiums are illustrative ranges.
class Product {
  const Product({
    required this.id,
    required this.category,
    required this.name,
    this.summary = '',
    this.benefits = const [],
    this.conditions = const [],
    this.exclusions = const [],
    this.premiumMin = 0,
    this.premiumMax = 0,
  });

  final String id;

  /// One of [policyKinds].
  final String category;
  final String name;
  final String summary;
  final List<String> benefits;
  final List<String> conditions;
  final List<String> exclusions;
  final int premiumMin;
  final int premiumMax;

  factory Product.fromJson(Map<String, dynamic> j) {
    final range = j['premiumRange'] as Map<String, dynamic>? ?? const {};
    return Product(
      id: j['id'] as String,
      category: j['category'] as String? ?? 'other',
      name: j['name'] as String? ?? '',
      summary: j['summary'] as String? ?? '',
      benefits: stringList(j['benefits']),
      conditions: stringList(j['conditions']),
      exclusions: stringList(j['exclusions']),
      premiumMin: range['min'] as int? ?? 0,
      premiumMax: range['max'] as int? ?? 0,
    );
  }
}

/// A request to an insurer, for me or for someone I love.
class Inquiry {
  const Inquiry({
    required this.id,
    required this.status,
    this.product,
    this.insurerName = '',
    this.forSelf = true,
    this.requesterName = '',
    this.subjectName = '',
    this.awaitingMyConsent = false,
    this.insurerNote = '',
    this.policyId,
    this.continueUrl,
    this.updatedAt,
  });

  final String id;

  /// awaiting_consent, sent, contacted, applying, issued, declined, withdrawn.
  final String status;
  final Product? product;
  final String insurerName;
  final bool forSelf;
  final String requesterName;
  final String subjectName;
  final bool awaitingMyConsent;
  final String insurerNote;
  final String? policyId;

  /// The insurer's own application (a mock link for now).
  final String? continueUrl;
  final DateTime? updatedAt;

  bool get closed => const {'issued', 'declined', 'withdrawn'}.contains(status);

  factory Inquiry.fromJson(Map<String, dynamic> j) => Inquiry(
    id: j['id'] as String,
    status: j['status'] as String? ?? 'sent',
    product: j['product'] == null
        ? null
        : Product.fromJson(j['product'] as Map<String, dynamic>),
    insurerName: j['insurerName'] as String? ?? '',
    forSelf: j['forSelf'] as bool? ?? true,
    requesterName: j['requesterName'] as String? ?? '',
    subjectName: j['subjectName'] as String? ?? '',
    awaitingMyConsent: j['awaitingMyConsent'] as bool? ?? false,
    insurerNote: j['insurerNote'] as String? ?? '',
    policyId: j['policyId'] as String?,
    continueUrl: j['continueUrl'] as String?,
    updatedAt: parseDate(j['updatedAt']),
  );
}

const goalKinds = [
  'debts',
  'income',
  'education',
  'funeral',
  'medical',
  'other',
];

class ProtectionGoal {
  const ProtectionGoal({
    required this.kind,
    required this.amount,
    this.note = '',
  });

  /// One of [goalKinds].
  final String kind;
  final int amount;
  final String note;

  factory ProtectionGoal.fromJson(Map<String, dynamic> j) => ProtectionGoal(
    kind: j['kind'] as String? ?? 'other',
    amount: j['amount'] as int? ?? 0,
    note: j['note'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'kind': kind,
    'amount': amount,
    'note': note,
  };
}

/// Goals next to recorded cover. [questions] are for a licensed
/// professional, never advice.
class ProtectionAnalysis {
  const ProtectionAnalysis({
    this.goals = const [],
    this.cover = const {},
    this.renewals = const [],
    this.questions = const [],
  });

  final List<ProtectionGoal> goals;

  /// Policy kind to (count, cover).
  final Map<String, ({int count, int cover})> cover;
  final List<({String policyId, String name, DateTime? on, int premium})>
  renewals;
  final List<String> questions;

  factory ProtectionAnalysis.fromJson(Map<String, dynamic> j) {
    final inv = j['inventory'] as Map<String, dynamic>? ?? const {};
    return ProtectionAnalysis(
      goals: [
        for (final g in j['goals'] as List? ?? const [])
          ProtectionGoal.fromJson(g as Map<String, dynamic>),
      ],
      cover: {
        for (final e in inv.entries)
          e.key: (
            count: (e.value as Map)['count'] as int? ?? 0,
            cover: (e.value as Map)['cover'] as int? ?? 0,
          ),
      },
      renewals: [
        for (final r in j['renewals'] as List? ?? const [])
          (
            policyId: (r as Map)['policyId'] as String,
            name: r['name'] as String? ?? '',
            on: parseDate(r['on']),
            premium: r['premium'] as int? ?? 0,
          ),
      ],
      questions: [
        for (final q in j['questions'] as List? ?? const [])
          (q as Map)['text'] as String? ?? '',
      ],
    );
  }
}
