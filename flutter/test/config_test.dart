import 'package:flutter_test/flutter_test.dart';
import 'package:mitr/core/config/app_config.dart';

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
}
