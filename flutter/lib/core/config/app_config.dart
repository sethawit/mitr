enum ApiMode { mock, remote }

/// Build-time configuration.
///
/// flutter run --dart-define=API_MODE=mock
/// flutter run --dart-define=API_MODE=remote --dart-define=API_BASE_URL=http://10.0.2.2:8000
class AppConfig {
  const AppConfig({
    required this.apiMode,
    required this.apiBaseUrl,
    this.devAuthToken,
    this.timeout = const Duration(seconds: 15),
    this.livingWillUrl = defaultLivingWillUrl,
  });

  /// Official Thai e-Living Will service (National Health Commission Office).
  static const defaultLivingWillUrl =
      'https://e-livingwill.nationalhealth.or.th/';

  final ApiMode apiMode;
  final String apiBaseUrl;

  /// Optional token for local integration testing with the FastAPI teammate.
  /// Sent as `Authorization: Bearer <token>`. Never ship a real secret here.
  final String? devAuthToken;
  final Duration timeout;
  final String livingWillUrl;

  factory AppConfig.fromEnvironment() {
    const mode = String.fromEnvironment('API_MODE', defaultValue: 'mock');
    const baseUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://localhost:8000',
    );
    const token = String.fromEnvironment('API_DEV_TOKEN');
    const livingWill = String.fromEnvironment(
      'LIVING_WILL_URL',
      defaultValue: defaultLivingWillUrl,
    );
    return AppConfig(
      apiMode: mode == 'remote' ? ApiMode.remote : ApiMode.mock,
      apiBaseUrl: baseUrl,
      devAuthToken: token.isEmpty ? null : token,
      livingWillUrl: livingWill,
    );
  }

  AppConfig copyWith({ApiMode? apiMode}) => AppConfig(
    apiMode: apiMode ?? this.apiMode,
    apiBaseUrl: apiBaseUrl,
    devAuthToken: devAuthToken,
    timeout: timeout,
    livingWillUrl: livingWillUrl,
  );
}
