/// Single source of FastAPI endpoint names.
///
/// PROPOSED contract (see README). None of these paths are confirmed by the
/// backend teammate yet; change them here once the OpenAPI spec lands.
/// `/me/...` paths act on the account behind the bearer token.
class ApiPaths {
  const ApiPaths._();

  static const prefix = '/api/v1';

  static const health = '/health';

  static const signUp = '$prefix/auth/signup';
  static const signIn = '$prefix/auth/signin';
  static const forgotQuestion = '$prefix/auth/forgot/question';
  static const forgotReset = '$prefix/auth/forgot/reset';
  static String invite(String code) => '$prefix/invites/$code';

  static const preparationNext = '$prefix/preparation/next';

  static const plan = '$prefix/me/plan';
  static String planItem(String id) => '$prefix/me/plan/items/$id';

  static const funeralAreas = '$prefix/funeral/areas';
  static const funeralVendors = '$prefix/funeral/vendors';
  static const funeralOrder = '$prefix/me/funeral-order';
  static const payments = '$prefix/me/funeral-order/payments';
  static String payment(String ref) => '$prefix/me/funeral-order/payments/$ref';

  static const files = '$prefix/me/files';
  static String file(String id) => '$prefix/me/files/$id';
  static const messages = '$prefix/me/messages';
  static String message(String id) => '$prefix/me/messages/$id';

  static const family = '$prefix/me/family';
  static const familyView = '$prefix/me/family-view';

  static const serviceRequests = '$prefix/me/service-requests';

  static const demoReset = '$prefix/demo/reset';
  static String demoPaid(String ref) => '$prefix/demo/payments/$ref/paid';
  static const demoAgePlan = '$prefix/demo/me/plan/age';
}
