import '../models/care.dart';
import '../models/people.dart';
import '../models/preparation.dart';
import '../models/wishes.dart';

/// Whole fictional demo dataset. Serialized as one JSON blob into
/// shared_preferences. NOT secure storage — never store real PHI here.
class MockState {
  MockState({
    required this.patients,
    required this.grants,
    required this.wishVersions,
    required this.livingWills,
    required this.funerals,
    required this.documents,
    required this.insurance,
    required this.preparation,
    required this.tasks,
    required this.organizers,
    required this.requests,
    required this.counter,
  });

  final Map<String, PatientSummary> patients;
  final Map<String, List<AccessGrant>> grants;

  /// All versions, newest last.
  final Map<String, List<Wish>> wishVersions;
  final Map<String, LivingWill> livingWills;
  final Map<String, FuneralPreference> funerals;
  final List<DocumentRecord> documents;
  final List<InsuranceRecord> insurance;

  /// Saved preparation answers per patient, in question order.
  final Map<String, List<PrepAnswer>> preparation;
  final List<FamilyTask> tasks;
  final List<FuneralOrganizer> organizers;
  final List<FuneralRequest> requests;
  int counter;

  String nextId(String prefix) {
    counter++;
    return '$prefix-${counter.toString().padLeft(4, '0')}';
  }

  Map<String, dynamic> toJson() => {
    'patients': patients.map((k, v) => MapEntry(k, v.toJson())),
    'grants': grants.map(
      (k, v) => MapEntry(k, v.map((g) => g.toJson()).toList()),
    ),
    'wishVersions': wishVersions.map(
      (k, v) => MapEntry(k, v.map((w) => w.toJson()).toList()),
    ),
    'livingWills': livingWills.map((k, v) => MapEntry(k, v.toJson())),
    'funerals': funerals.map((k, v) => MapEntry(k, v.toJson())),
    'documents': documents.map((e) => e.toJson()).toList(),
    'insurance': insurance.map((e) => e.toJson()).toList(),
    'preparation': preparation.map(
      (k, v) => MapEntry(k, v.map((a) => a.toJson()).toList()),
    ),
    'tasks': tasks.map((e) => e.toJson()).toList(),
    'organizers': organizers.map((e) => e.toJson()).toList(),
    'requests': requests.map((e) => e.toJson()).toList(),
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
      patients: map('patients', PatientSummary.fromJson),
      grants: mapList('grants', AccessGrant.fromJson),
      wishVersions: mapList('wishVersions', Wish.fromJson),
      livingWills: map('livingWills', LivingWill.fromJson),
      funerals: map('funerals', FuneralPreference.fromJson),
      documents: list('documents', DocumentRecord.fromJson),
      insurance: list('insurance', InsuranceRecord.fromJson),
      preparation: mapList('preparation', PrepAnswer.fromJson),
      tasks: list('tasks', FamilyTask.fromJson),
      organizers: list('organizers', FuneralOrganizer.fromJson),
      requests: list('requests', FuneralRequest.fromJson),
      counter: j['counter'] as int? ?? 1000,
    );
  }
}
