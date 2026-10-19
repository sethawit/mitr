/// Single source of FastAPI endpoint names.
///
/// Served by `../backend`; its OpenAPI docs are at `/docs`.
/// `/me/...` paths act on the account behind the bearer token.
class ApiPaths {
  const ApiPaths._();

  static const prefix = '/api/v1';

  static const health = '/health';
  static const config = '$prefix/config';

  static const signUp = '$prefix/auth/signup';
  static const signIn = '$prefix/auth/signin';
  static const forgotQuestion = '$prefix/auth/forgot/question';
  static const forgotReset = '$prefix/auth/forgot/reset';
  static String invite(String code) => '$prefix/invites/$code';

  static const preparationNext = '$prefix/preparation/next';
  static const chatNext = '$prefix/chat/next';

  static const plan = '$prefix/me/plan';
  static String planItem(String id) => '$prefix/me/plan/items/$id';

  static const funeralAreas = '$prefix/funeral/areas';
  static const funeralVendors = '$prefix/funeral/vendors';
  static const funeralOrder = '$prefix/me/funeral-order';
  static const funeralPackage = '$prefix/funeral/package';
  static const funeralConfirm = '$prefix/me/funeral-order/confirm';
  static const payments = '$prefix/me/funeral-order/payments';
  static String payment(String ref) => '$prefix/me/funeral-order/payments/$ref';

  static const hospitals = '$prefix/hospitals';
  static const therapists = '$prefix/therapists';
  static String therapist(String id) => '$prefix/therapists/$id';
  static const therapyPlans = '$prefix/me/therapy-plans';
  static String therapyConfirm(String planId) =>
      '$prefix/me/therapy-plans/$planId/confirm';
  static String therapyPayments(String planId) =>
      '$prefix/me/therapy-plans/$planId/payments';
  static String therapyPayment(String ref) =>
      '$prefix/me/therapy-plans/payments/$ref';

  static const files = '$prefix/me/files';
  static String file(String id) => '$prefix/me/files/$id';
  static const messages = '$prefix/me/messages';
  static String message(String id) => '$prefix/me/messages/$id';

  static const family = '$prefix/me/family';
  static const familyView = '$prefix/me/family-view';

  static const serviceRequests = '$prefix/me/service-requests';

  static String member(String id) => '$prefix/me/family/$id';
  static String fileContent(String id) => '$prefix/me/files/$id/content';
  static const tasks = '$prefix/me/tasks';
  static String task(String id) => '$prefix/me/tasks/$id';
  static const afterLoss = '$prefix/me/tasks/after-loss';
  static const activity = '$prefix/me/activity';
  static const wishes = '$prefix/me/wishes';
  static const wishesDraft = '$prefix/me/wishes/draft';
  static const brief = '$prefix/me/brief';
  static const vault = '$prefix/me/vault';
  static String vaultItem(String id) => '$prefix/me/vault/$id';
  static const memorial = '$prefix/me/memorial';
  static const memories = '$prefix/me/memories';
  static String memory(String id) => '$prefix/me/memories/$id';
  static const legacyMessages = '$prefix/me/legacy/messages';
  static String publicMemorial(String slug) => '$prefix/memorials/$slug';
}
