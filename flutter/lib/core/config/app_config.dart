/// Build-time configuration.
///
/// flutter run --dart-define=API_BASE_URL=https://api.example.com
class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    this.devAuthToken,
    this.timeout = const Duration(seconds: 15),
    this.livingWillUrl = defaultLivingWillUrl,
    this.teamPhone = '',
    this.teamLine = '',
    this.memorialBaseUrl = 'http://localhost:5173/memorial/',
  });

  /// Official Thai e-Living Will service (National Health Commission Office).
  static const defaultLivingWillUrl =
      'https://e-livingwill.nationalhealth.or.th/';

  final String apiBaseUrl;

  /// Optional token sent while signed out, for local testing only.
  /// Sent as `Authorization: Bearer <token>`. Never ship a real secret here.
  final String? devAuthToken;
  final Duration timeout;
  final String livingWillUrl;

  /// How families reach the Mitr team; rows are hidden while empty.
  final String teamPhone;
  final String teamLine;

  /// Where published memorial pages live; the slug is appended.
  final String memorialBaseUrl;

  /// Mock data unless the build names an API (`API_BASE_URL`) or turns it
  /// off (`MOCK=false`). The default flips once production is deployed.
  bool get useMock => const bool.fromEnvironment(
    'MOCK',
    defaultValue: !bool.hasEnvironment('API_BASE_URL'),
  );

  factory AppConfig.fromEnvironment() {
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
      apiBaseUrl: baseUrl,
      devAuthToken: token.isEmpty ? null : token,
      livingWillUrl: livingWill,
      teamPhone: const String.fromEnvironment('TEAM_PHONE'),
      teamLine: const String.fromEnvironment('TEAM_LINE'),
      memorialBaseUrl: const String.fromEnvironment(
        'MEMORIAL_BASE_URL',
        defaultValue: 'http://localhost:5173/memorial/',
      ),
    );
  }
}
