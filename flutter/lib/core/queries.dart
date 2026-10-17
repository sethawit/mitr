import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/account.dart';
import '../data/models/funeral.dart';
import '../data/models/preparation.dart';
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

final areasProvider = FutureProvider<List<ServiceArea>>(
  (ref) => _repos(ref).funeral.listAreas(),
);

final vendorsProvider = FutureProvider.family<List<Vendor>, String>(
  (ref, areaId) => _repos(ref).funeral.listVendors(areaId),
);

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

final familyViewProvider = FutureProvider<FamilyView>(
  (ref) => _repos(ref).family.familyView(),
);

final requestsProvider = FutureProvider<List<ServiceRequest>>(
  (ref) => _repos(ref).services.listRequests(),
);
