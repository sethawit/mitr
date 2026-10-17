import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/mock/mock_repository.dart';
import '../data/remote/remote_repository.dart';
import '../data/repositories/repositories.dart';
import 'config/app_config.dart';
import 'demo/demo_session.dart';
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

final reposProvider = Provider<AppRepositories>((ref) {
  final mode = ref.watch(apiModeProvider);
  if (mode == ApiMode.mock) {
    return MockRepository(
      ref.watch(mockStoreProvider),
      latency: ref.watch(mockLatencyProvider),
    ).asBundle();
  }
  final config = ref.watch(initialConfigProvider).copyWith(apiMode: mode);
  final userId = ref.watch(sessionProvider.select((s) => s.user?.id));
  return RemoteRepository(ApiClient(config, demoUserId: userId)).asBundle();
});

/// Bumped after every successful mutation so all views re-fetch. This is what
/// makes caregiver/organizer views reflect sharing changes immediately.
class RefreshNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final refreshProvider = NotifierProvider<RefreshNotifier, int>(
  RefreshNotifier.new,
);
