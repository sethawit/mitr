import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/mock/mock_repository.dart';
import '../data/remote/remote_repository.dart';
import '../data/repositories/repositories.dart';
import 'config/app_config.dart';
import 'session/session.dart';
import 'network/api_client.dart';

/// Overridden in main() / tests.
final prefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(),
);
final mockStoreProvider = Provider<MockStore>(
  (ref) => throw UnimplementedError(),
);
final initialConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);
final mockLatencyProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 150),
);

/// Current API mode. Starts from `--dart-define=API_MODE`; the user may switch
/// to mock explicitly (labeled) when the backend is unreachable.
class ApiModeNotifier extends Notifier<ApiMode> {
  @override
  ApiMode build() => ref.watch(initialConfigProvider).apiMode;

  void set(ApiMode mode) => state = mode;
}

final apiModeProvider = NotifierProvider<ApiModeNotifier, ApiMode>(
  ApiModeNotifier.new,
);

/// App language (TH default, EN optional), remembered across restarts.
class LocaleNotifier extends Notifier<Locale> {
  static const _key = 'mitr_locale';
  static const supported = ['th', 'en'];

  @override
  Locale build() {
    final saved = ref.watch(prefsProvider).getString(_key);
    final locale = Locale(supported.contains(saved) ? saved! : 'th');
    Intl.defaultLocale = locale.languageCode;
    return locale;
  }

  void set(String languageCode) {
    if (!supported.contains(languageCode)) return;
    ref.read(prefsProvider).setString(_key, languageCode);
    Intl.defaultLocale = languageCode;
    state = Locale(languageCode);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

final reposProvider = Provider<AppRepositories>((ref) {
  final mode = ref.watch(apiModeProvider);
  final lang = ref.watch(localeProvider).languageCode;
  final session = ref.watch(sessionProvider);
  if (mode == ApiMode.mock) {
    return MockRepository(
      ref.watch(mockStoreProvider),
      accountId: session?.account.id,
      latency: ref.watch(mockLatencyProvider),
      languageCode: lang,
    ).asBundle();
  }
  final config = ref.watch(initialConfigProvider).copyWith(apiMode: mode);
  return RemoteRepository(
    ApiClient(config, token: session?.token, languageCode: lang),
  ).asBundle();
});

/// Bumped after every successful mutation so all views re-fetch. This is what
/// keeps every screen in step after a save.
class RefreshNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final refreshProvider = NotifierProvider<RefreshNotifier, int>(
  RefreshNotifier.new,
);

/// Opens an outside link (e-Living Will, 2C2P). Swapped out in tests.
final linkOpenerProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);
