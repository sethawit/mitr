import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/account.dart';
import '../data/models/care.dart';
import '../data/models/funeral.dart';
import '../data/models/insurance.dart';
import '../data/models/preparation.dart';
import '../data/models/therapy.dart';
import '../data/models/vault.dart';
import '../data/repositories/repositories.dart';
import 'providers.dart';

/// Read-side providers. Each one watches [refreshProvider], so a mutation
/// re-fetches through the repositories.
AppRepositories _repos(Ref ref) {
  ref.watch(refreshProvider);
  return ref.watch(reposProvider);
}

final planProvider = FutureProvider<CarePlan?>(
  (ref) => _repos(ref).plan.getPlan(),
);

final livingWillProvider = FutureProvider<LivingWillState>(
  (ref) => _repos(ref).plan.livingWill(),
);

final passingReportProvider = FutureProvider<PassingReport>(
  (ref) => _repos(ref).services.passingReport(),
);

final areasProvider = FutureProvider<List<ServiceArea>>(
  (ref) => _repos(ref).funeral.listAreas(),
);

/// Keyed by `{"area":…, "prefs":…}` as JSON, so equal searches share one
/// request.
final vendorsProvider = FutureProvider.family<List<Vendor>, String>((ref, key) {
  final j = jsonDecode(key) as Map<String, dynamic>;
  final prefs = j['prefs'] as Map<String, dynamic>?;
  return _repos(ref).funeral.listVendors(
    j['area'] as String,
    prefs: prefs == null ? null : FuneralPreferences.fromJson(prefs),
  );
});

final packageProvider = FutureProvider.family<Map<VendorKind, String>, String>((
  ref,
  key,
) {
  final j = jsonDecode(key) as Map<String, dynamic>;
  return _repos(ref).funeral.suggestPackage(
    j['area'] as String,
    FuneralPreferences.fromJson(j['prefs'] as Map<String, dynamic>),
  );
});

String vendorQuery(String areaId, FuneralPreferences? prefs) =>
    jsonEncode({'area': areaId, 'prefs': prefs?.toJson()});

final orderProvider = FutureProvider<FuneralOrder>(
  (ref) => _repos(ref).funeral.getOrder(),
);

final filesProvider = FutureProvider<List<VaultFile>>(
  (ref) => _repos(ref).vault.listFiles(),
);

final messagesProvider = FutureProvider<List<LastMessage>>(
  (ref) => _repos(ref).vault.listMessages(),
);

final membersProvider = FutureProvider<List<FamilyMember>>(
  (ref) => _repos(ref).family.listMembers(),
);

/// My own family circle, whoever the Family view is looking at.
final myMembersProvider = FutureProvider<List<FamilyMember>>(
  (ref) => _repos(ref).family.listMembers(own: true),
);

final familyViewProvider = FutureProvider<FamilyView>(
  (ref) => _repos(ref).family.familyView(),
);

final hospitalsProvider = FutureProvider<List<Hospital>>(
  (ref) => _repos(ref).therapy.listHospitals(),
);

/// Whether orders are paid through 2C2P or confirmed and paid by arrangement.
final paymentsEnabledProvider = FutureProvider<bool>(
  (ref) => ref.watch(reposProvider).config.paymentsEnabled(),
);

final therapyPlansProvider = FutureProvider<List<TherapyPlan>>(
  (ref) => _repos(ref).therapy.listTherapyPlans(),
);

final therapistProvider = FutureProvider.family<Therapist?, String>(
  (ref, id) => _repos(ref).therapy.getTherapist(id),
);

/// Search results, keyed by the need as JSON so equal searches share one
/// request.
final therapistSearchProvider = FutureProvider.autoDispose
    .family<List<Therapist>, String>(
      (ref, needJson) => _repos(ref).therapy.searchTherapists(
        TherapyNeed.fromJson(jsonDecode(needJson) as Map<String, dynamic>),
      ),
    );

final tasksProvider = FutureProvider<List<CareTask>>(
  (ref) => _repos(ref).care.listTasks(),
);

final activityProvider = FutureProvider<List<ActivityItem>>(
  (ref) => _repos(ref).care.activity(),
);

final vaultItemsProvider = FutureProvider<List<VaultItem>>(
  (ref) => _repos(ref).vault.listItems(),
);

final wishesProvider = FutureProvider<Wishes>(
  (ref) => _repos(ref).care.wishes(),
);

final memorialProvider = FutureProvider<Memorial>(
  (ref) => _repos(ref).care.memorial(),
);

final messagesForMeProvider = FutureProvider<List<ReleasedMessage>>(
  (ref) => _repos(ref).care.messagesForMe(),
);

final policiesProvider = FutureProvider<List<Policy>>(
  (ref) => _repos(ref).insurance.listPolicies(),
);

final insurersProvider = FutureProvider<List<Insurer>>(
  (ref) => _repos(ref).insurance.insurers(),
);

final summaryProvider = FutureProvider<ProtectionSummary>(
  (ref) => _repos(ref).insurance.summary(),
);

final familyProtectionProvider = FutureProvider<List<FamilyProtection>>(
  (ref) => _repos(ref).insurance.familyProtection(),
);

final claimsProvider = FutureProvider<List<ClaimCase>>(
  (ref) => _repos(ref).insurance.listClaims(),
);

final productsProvider = FutureProvider<List<Product>>(
  (ref) => _repos(ref).insurance.products(),
);

final inquiriesProvider = FutureProvider<List<Inquiry>>(
  (ref) => _repos(ref).insurance.inquiries(),
);

final analysisProvider = FutureProvider<ProtectionAnalysis>(
  (ref) => _repos(ref).insurance.analysis(),
);
