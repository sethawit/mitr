import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/care.dart';
import '../data/models/people.dart';
import '../data/models/wishes.dart';
import '../data/repositories/repositories.dart';
import 'demo/demo_session.dart';
import 'providers.dart';

/// Read-side providers. Each one watches [refreshProvider] and the current
/// persona, so a mutation or a role switch re-fetches through repositories.
(AppRepositories, DemoUser) _ctx(Ref ref) {
  ref.watch(refreshProvider);
  return (ref.watch(reposProvider), ref.watch(currentUserProvider));
}

final patientProvider = FutureProvider.family<PatientSummary, String>((
  ref,
  id,
) {
  final (r, _) = _ctx(ref);
  return r.patients.getPatient(id);
});

final accessProvider = FutureProvider.family<List<AccessGrant>, String>((
  ref,
  id,
) {
  final (r, _) = _ctx(ref);
  return r.patients.getAccess(id);
});

final wishProvider = FutureProvider.family<Wish?, String>((ref, id) {
  final (r, u) = _ctx(ref);
  return r.wishes.getWish(id, u);
});

final wishHistoryProvider = FutureProvider.family<List<Wish>, String>((
  ref,
  id,
) {
  final (r, _) = _ctx(ref);
  return r.wishes.getWishHistory(id);
});

final livingWillProvider = FutureProvider.family<LivingWill, String>((ref, id) {
  final (r, u) = _ctx(ref);
  return r.wishes.getLivingWill(id, u);
});

final funeralProvider = FutureProvider.family<FuneralPreference, String>((
  ref,
  id,
) {
  final (r, u) = _ctx(ref);
  return r.wishes.getFuneral(id, u);
});

final documentsProvider = FutureProvider.family<List<DocumentRecord>, String>((
  ref,
  id,
) {
  final (r, u) = _ctx(ref);
  return r.legacy.listDocuments(id, u);
});

final insuranceProvider = FutureProvider.family<List<InsuranceRecord>, String>((
  ref,
  id,
) {
  final (r, u) = _ctx(ref);
  return r.legacy.listInsurance(id, u);
});

typedef RangeArg = ({String patientId, int? days});

final symptomsProvider = FutureProvider.family<List<SymptomReport>, RangeArg>((
  ref,
  a,
) {
  final (r, u) = _ctx(ref);
  return r.symptoms.listSymptoms(a.patientId, u, days: a.days);
});

final checkInsProvider = FutureProvider.family<List<CheckIn>, String>((
  ref,
  id,
) {
  final (r, u) = _ctx(ref);
  return r.symptoms.listCheckIns(id, u);
});

final timelineProvider = FutureProvider.family<List<TreatmentEvent>, String>((
  ref,
  id,
) {
  final (r, u) = _ctx(ref);
  return r.treatment.getTimeline(id, u);
});

final labsProvider = FutureProvider.family<List<LabResult>, String>((ref, id) {
  final (r, u) = _ctx(ref);
  return r.treatment.getLabs(id, u);
});

final guidesProvider = FutureProvider<List<CareGuideArticle>>((ref) {
  final (r, _) = _ctx(ref);
  return r.care.listGuides();
});

final tasksProvider = FutureProvider.family<List<FamilyTask>, String>((
  ref,
  id,
) {
  final (r, u) = _ctx(ref);
  return r.care.listTasks(id, u);
});

final rosterProvider = FutureProvider<List<RosterItem>>((ref) {
  final (r, _) = _ctx(ref);
  return r.clinic.roster();
});

final alertsProvider = FutureProvider.family<List<Alert>, String?>((
  ref,
  patientId,
) {
  final (r, _) = _ctx(ref);
  return r.clinic.listAlerts(patientId: patientId);
});

final notesProvider = FutureProvider.family<List<NursingNote>, String>((
  ref,
  id,
) {
  final (r, _) = _ctx(ref);
  return r.clinic.listNotes(id);
});

final visitSummaryProvider = FutureProvider.family<VisitSummary, RangeArg>((
  ref,
  a,
) {
  final (r, _) = _ctx(ref);
  return r.clinic.visitSummary(a.patientId, days: a.days ?? 90);
});

final organizersProvider = FutureProvider<List<FuneralOrganizer>>((ref) {
  final (r, _) = _ctx(ref);
  return r.funeral.listOrganizers();
});

final patientRequestsProvider =
    FutureProvider.family<List<FuneralRequest>, String>((ref, id) {
      final (r, u) = _ctx(ref);
      return r.funeral.requestsForPatient(id, u);
    });

final organizerRequestsProvider =
    FutureProvider.family<List<FuneralRequest>, String>((ref, orgId) {
      final (r, _) = _ctx(ref);
      return r.funeral.requestsForOrganizer(orgId);
    });
