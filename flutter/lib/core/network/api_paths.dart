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
  static String preparation(String id) => '$prefix/patients/$id/preparation';
  static String preparationNext(String id) =>
      '$prefix/patients/$id/preparation/next';
  static const careGuides = '$prefix/care-guides';
  static String tasks(String id) => '$prefix/patients/$id/tasks';
  static String task(String id, String taskId) =>
      '$prefix/patients/$id/tasks/$taskId';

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
