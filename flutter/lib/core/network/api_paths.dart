/// Single source of FastAPI endpoint names.
///
/// PROPOSED contract (CLAUDE.md section 7). None of these paths are confirmed
/// by the backend teammate yet; change them here once the OpenAPI spec lands.
class ApiPaths {
  const ApiPaths._();

  static const prefix = '/api/v1';

  static const health = '/health';
  static const me = '$prefix/me';

  static String patient(String id) => '$prefix/patients/$id';
  static String access(String id) => '$prefix/patients/$id/access';
  static String wishes(String id) => '$prefix/patients/$id/wishes';
  static String wish(String wishId) => '$prefix/wishes/$wishId';
  static String livingWill(String id) => '$prefix/patients/$id/living-will';
  static String funeralPreferences(String id) =>
      '$prefix/patients/$id/funeral-preferences';
  static String documents(String id) => '$prefix/patients/$id/documents';
  static String insurance(String id) => '$prefix/patients/$id/insurance';
  static String insuranceItem(String id, String insuranceId) =>
      '$prefix/patients/$id/insurance/$insuranceId';
  static String symptoms(String id) => '$prefix/patients/$id/symptoms';
  static String checkIns(String id) => '$prefix/patients/$id/check-ins';
  static String treatmentTimeline(String id) =>
      '$prefix/patients/$id/treatment-timeline';
  static String labs(String id) => '$prefix/patients/$id/labs';
  static const careGuides = '$prefix/care-guides';
  static String tasks(String id) => '$prefix/patients/$id/tasks';
  static String task(String id, String taskId) =>
      '$prefix/patients/$id/tasks/$taskId';

  static const clinicPatients = '$prefix/clinic/patients';
  static const clinicAlerts = '$prefix/clinic/alerts';
  static String clinicAlert(String id) => '$prefix/clinic/alerts/$id';
  static String nursingNotes(String patientId) =>
      '$prefix/clinic/patients/$patientId/nursing-notes';
  static String nursingNote(String noteId) => '$prefix/clinic/notes/$noteId';
  static String visitSummary(String patientId) =>
      '$prefix/clinic/patients/$patientId/visit-summary';

  static String verifyDeath(String patientId) =>
      '$prefix/demo/patients/$patientId/verify-death';
  static const demoReset = '$prefix/demo/reset';

  static const funeralOrganizers = '$prefix/funeral/organizers';
  static const funeralRequests = '$prefix/funeral/requests';
  static String funeralRequest(String id) => '$prefix/funeral/requests/$id';
  static String funeralQuotes(String id) =>
      '$prefix/funeral/requests/$id/quotes';

  static const aiWishesSummary = '$prefix/ai/wishes-summary';
  static const aiSymptomSummary = '$prefix/ai/symptom-summary';
  static const aiCareGuideAnswer = '$prefix/ai/care-guide-answer';
}
