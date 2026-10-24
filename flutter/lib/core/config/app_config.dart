/// Where a build runs. Only [demo] answers from the recorded snapshot;
/// [staging] and [production] talk to a real API and never fall back to it.
enum AppEnvironment { demo, staging, production }

/// A build whose defines would let it run unsafely, such as a production
/// build without an https API.
class ConfigError implements Exception {
  const ConfigError(this.message);

  final String message;

  @override
  String toString() => 'ConfigError: $message';
}

/// Build-time configuration.
///
/// flutter run --dart-define=APP_ENV=staging --dart-define=API_BASE_URL=https://api.example.com
class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    this.environment = AppEnvironment.staging,
    this.devAuthToken,
    this.timeout = const Duration(seconds: 15),
    this.livingWillUrl = defaultLivingWillUrl,
    this.teamPhone = '',
    this.teamLine = '',
    this.memorialBaseUrl = defaultMemorialBaseUrl,
    this.circleNav = false,
    this.sentryDsn,
  });

  /// Official Thai e-Living Will service (National Health Commission Office).
  static const defaultLivingWillUrl =
      'https://e-livingwill.nationalhealth.or.th/';
  static const defaultApiBaseUrl = 'http://localhost:8000';
  static const defaultMemorialBaseUrl = 'http://localhost:5173/memorial/';

  final AppEnvironment environment;
  final String apiBaseUrl;

  /// Optional token sent while signed out, for local testing only.
  /// Sent as `Authorization: Bearer <token>`. Refused in production.
  final String? devAuthToken;
  final Duration timeout;
  final String livingWillUrl;

  /// How families reach the Mitr team; rows are hidden while empty.
  final String teamPhone;
  final String teamLine;

  /// Where published memorial pages live; the slug is appended.
  final String memorialBaseUrl;

  /// The situation-first welcome and the Home, My Circle and My Space tabs,
  /// in place of the three planning steps. `--dart-define=CIRCLE_NAV=true`.
  final bool circleNav;

  /// Crash reports go to Sentry only when set: `--dart-define=SENTRY_DSN=`.
  final String? sentryDsn;

  bool get useMock => environment == AppEnvironment.demo;

  factory AppConfig.fromEnvironment() => AppConfig.parse(
    appEnv: const String.fromEnvironment('APP_ENV'),
    apiBaseUrl: const bool.hasEnvironment('API_BASE_URL')
        ? const String.fromEnvironment('API_BASE_URL')
        : null,
    mock: const bool.hasEnvironment('MOCK')
        ? const bool.fromEnvironment('MOCK')
        : null,
    devAuthToken: const String.fromEnvironment('API_DEV_TOKEN'),
    livingWillUrl: const String.fromEnvironment(
      'LIVING_WILL_URL',
      defaultValue: defaultLivingWillUrl,
    ),
    teamPhone: const String.fromEnvironment('TEAM_PHONE'),
    teamLine: const String.fromEnvironment('TEAM_LINE'),
    memorialBaseUrl: const String.fromEnvironment(
      'MEMORIAL_BASE_URL',
      defaultValue: defaultMemorialBaseUrl,
    ),
    circleNav: const bool.fromEnvironment('CIRCLE_NAV'),
    sentryDsn: const String.fromEnvironment('SENTRY_DSN'),
  );

  /// Resolves the build's defines. Without `APP_ENV`, older builds keep
  /// their meaning: `MOCK=false` or an `API_BASE_URL` is staging, anything
  /// else the demo. Production must say so and point at https services.
  static AppConfig parse({
    String appEnv = '',
    String? apiBaseUrl,
    bool? mock,
    String devAuthToken = '',
    String livingWillUrl = defaultLivingWillUrl,
    String teamPhone = '',
    String teamLine = '',
    String memorialBaseUrl = defaultMemorialBaseUrl,
    bool circleNav = false,
    String sentryDsn = '',
  }) {
    final environment = switch (appEnv) {
      '' when mock ?? apiBaseUrl == null => AppEnvironment.demo,
      '' => AppEnvironment.staging,
      _ =>
        AppEnvironment.values.asNameMap()[appEnv] ??
            (throw ConfigError('Unknown APP_ENV "$appEnv"')),
    };
    if (environment != AppEnvironment.demo && mock == true) {
      throw ConfigError('MOCK=true is only allowed with APP_ENV=demo');
    }
    if (environment == AppEnvironment.production) {
      if (apiBaseUrl == null || !apiBaseUrl.startsWith('https://')) {
        throw const ConfigError('Production needs an https API_BASE_URL');
      }
      if (!memorialBaseUrl.startsWith('https://')) {
        throw const ConfigError('Production needs an https MEMORIAL_BASE_URL');
      }
      if (devAuthToken.isNotEmpty) {
        throw const ConfigError('API_DEV_TOKEN is not allowed in production');
      }
    }
    return AppConfig(
      environment: environment,
      apiBaseUrl: apiBaseUrl ?? defaultApiBaseUrl,
      devAuthToken: devAuthToken.isEmpty ? null : devAuthToken,
      livingWillUrl: livingWillUrl,
      teamPhone: teamPhone,
      teamLine: teamLine,
      memorialBaseUrl: memorialBaseUrl,
      circleNav: circleNav,
      sentryDsn: sentryDsn.isEmpty ? null : sentryDsn,
    );
  }
}
