import 'package:flutter_test/flutter_test.dart';
import 'package:mitr/core/config/app_config.dart';
import 'package:mitr/core/crash_reporting.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() {
  test('a build with no defines is the demo', () {
    expect(AppConfig.parse().environment, AppEnvironment.demo);
    expect(AppConfig.parse().useMock, isTrue);
  });

  test('older builds that name an API or turn mock off are staging', () {
    final api = AppConfig.parse(apiBaseUrl: 'http://10.0.2.2:8000');
    expect(api.environment, AppEnvironment.staging);
    expect(api.apiBaseUrl, 'http://10.0.2.2:8000');
    expect(AppConfig.parse(mock: false).useMock, isFalse);
    expect(
      AppConfig.parse(mock: true, apiBaseUrl: 'http://x').environment,
      AppEnvironment.demo,
    );
  });

  test('production never reads the snapshot', () {
    final prod = AppConfig.parse(
      appEnv: 'production',
      apiBaseUrl: 'https://api.mitr.example',
      memorialBaseUrl: 'https://mitr.example/memorial/',
    );
    expect(prod.environment, AppEnvironment.production);
    expect(prod.useMock, isFalse);
  });

  test('unsafe production builds refuse to start', () {
    AppConfig prod({
      String? api = 'https://api.mitr.example',
      String memorial = 'https://mitr.example/memorial/',
      bool? mock,
      String token = '',
    }) => AppConfig.parse(
      appEnv: 'production',
      apiBaseUrl: api,
      memorialBaseUrl: memorial,
      mock: mock,
      devAuthToken: token,
    );

    expect(() => prod(api: null), throwsA(isA<ConfigError>()));
    expect(
      () => prod(api: 'http://api.mitr.example'),
      throwsA(isA<ConfigError>()),
    );
    expect(
      () => prod(memorial: AppConfig.defaultMemorialBaseUrl),
      throwsA(isA<ConfigError>()),
    );
    expect(() => prod(mock: true), throwsA(isA<ConfigError>()));
    expect(() => prod(token: 'dev'), throwsA(isA<ConfigError>()));
  });

  test('staging may not turn mock on, and unknown environments fail', () {
    expect(
      () => AppConfig.parse(appEnv: 'staging', mock: true),
      throwsA(isA<ConfigError>()),
    );
    expect(() => AppConfig.parse(appEnv: 'prod'), throwsA(isA<ConfigError>()));
  });

  test('crash reporting stays off without a Sentry DSN', () {
    expect(AppConfig.parse().sentryDsn, isNull);
    expect(
      AppConfig.parse(sentryDsn: 'https://k@o1.ingest.sentry.io/2').sentryDsn,
      'https://k@o1.ingest.sentry.io/2',
    );
  });

  test('a crash report carries no request and no email', () {
    final event = scrubEvent(
      SentryEvent(
        request: SentryRequest(
          url: 'https://api.mitr.example/api/v1/me/wishes',
          data: {'text': 'ไม่ต้องการใส่ท่อช่วยหายใจ'},
          headers: {'Authorization': 'Bearer secret'},
        ),
        user: SentryUser(id: 'acc_1', email: 'mali@example.com'),
        breadcrumbs: [Breadcrumb(message: '/family/per_mali/vault')],
      ),
      Hint(),
    );
    expect(event.request, isNull);
    expect(event.user, isNull);
    expect(event.breadcrumbs, isNull);
  });
}
