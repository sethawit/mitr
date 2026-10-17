import '../models/care.dart';
import '../models/people.dart';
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
    required this.symptoms,
    required this.checkIns,
    required this.treatment,
    required this.labs,
    required this.alerts,
    required this.notes,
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
  final List<SymptomReport> symptoms;
  final List<CheckIn> checkIns;
  final List<TreatmentEvent> treatment;
  final List<LabResult> labs;
  final List<Alert> alerts;
  final List<NursingNote> notes;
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
    'symptoms': symptoms.map((e) => e.toJson()).toList(),
    'checkIns': checkIns.map((e) => e.toJson()).toList(),
    'treatment': treatment.map((e) => e.toJson()).toList(),
    'labs': labs.map((e) => e.toJson()).toList(),
    'alerts': alerts.map((e) => e.toJson()).toList(),
    'notes': notes.map((e) => e.toJson()).toList(),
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
      symptoms: list('symptoms', SymptomReport.fromJson),
      checkIns: list('checkIns', CheckIn.fromJson),
      treatment: list('treatment', TreatmentEvent.fromJson),
      labs: list('labs', LabResult.fromJson),
      alerts: list('alerts', Alert.fromJson),
      notes: list('notes', NursingNote.fromJson),
      tasks: list('tasks', FamilyTask.fromJson),
      organizers: list('organizers', FuneralOrganizer.fromJson),
      requests: list('requests', FuneralRequest.fromJson),
      counter: j['counter'] as int? ?? 1000,
    );
  }
}
