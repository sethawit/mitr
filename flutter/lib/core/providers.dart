import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/mock/mock_data_source.dart';
import '../data/mock/mock_store.dart';
import '../data/models/account.dart';
import '../data/sources/api_data_source.dart';

import '../data/remote/remote_repository.dart';
import '../data/repositories/repositories.dart';
import 'config/app_config.dart';
import 'session/session.dart';
import 'network/api_client.dart';

/// Overridden in main() / tests.
final prefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(),
);
final configProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);

/// The recorded demo data, loaded at start while the app runs on mock
/// data (see [AppConfig.useMock]); null when it talks to a real API.
final mockStoreProvider = Provider<MockStore?>((ref) => null);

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

/// Whether the three-card guide has been seen on this device.
class GuideSeenNotifier extends Notifier<bool> {
  static const _key = 'mitr_guide_seen';

  @override
  bool build() => ref.watch(prefsProvider).getBool(_key) ?? false;

  void markSeen() {
    ref.read(prefsProvider).setBool(_key, true);
    state = true;
  }
}

final guideSeenProvider = NotifierProvider<GuideSeenNotifier, bool>(
  GuideSeenNotifier.new,
);

/// Whose plan the tabs show: your own (null) or that of someone whose
/// family circle you belong to. A patient starts on their own plan; anyone
/// else on the first person they help.
class SelectedPersonNotifier extends Notifier<String?> {
  static const _key = 'mitr_selected_person';

  @override
  String? build() {
    final account = ref.watch(sessionProvider)?.account;
    if (account == null) return null;
    final saved = ref.watch(prefsProvider).getString(_key);
    final ids = account.caringFor.map((c) => c.personId);
    if (saved != null && (saved == account.personId || ids.contains(saved))) {
      return saved == account.personId ? null : saved;
    }
    return account.isPatient || account.caringFor.isEmpty
        ? null
        : account.caringFor.first.personId;
  }

  void select(String? personId) {
    final prefs = ref.read(prefsProvider);
    final me = ref.read(sessionProvider)?.account.personId;
    prefs.setString(_key, personId ?? me ?? '');
    state = personId;
  }
}

final selectedPersonProvider =
    NotifierProvider<SelectedPersonNotifier, String?>(
      SelectedPersonNotifier.new,
    );

/// Whose records requests act on (`?for=`); null for your own.
final subjectProvider = Provider<String?>(
  (ref) => ref.watch(selectedPersonProvider),
);

/// The person whose plan the tabs show when it is not your own.
final planPersonProvider = Provider<CaredFor?>((ref) {
  final id = ref.watch(subjectProvider);
  final caring = ref.watch(sessionProvider)?.account.caringFor ?? const [];
  return caring.where((c) => c.personId == id).firstOrNull;
});

/// The token from entering the password again, for the few minutes it
/// lasts; signing in or out drops it.
class StepUpNotifier extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(sessionProvider);
    return null;
  }

  void set(String? token) => state = token;
}

final stepUpProvider = NotifierProvider<StepUpNotifier, String?>(
  StepUpNotifier.new,
);

final reposProvider = Provider<AppRepositories>((ref) {
  final lang = ref.watch(localeProvider).languageCode;
  final session = ref.watch(sessionProvider);
  final stepUp = ref.watch(stepUpProvider);
  final store = ref.watch(mockStoreProvider);
  final ApiDataSource source = store != null
      ? MockDataSource(
          store,
          token: session?.token,
          languageCode: lang,
          subjectId: ref.watch(subjectProvider),
          reauthToken: stepUp,
        )
      : ApiClient(
          ref.watch(configProvider),
          token: session?.token,
          languageCode: lang,
          subjectId: ref.watch(subjectProvider),
          reauthToken: stepUp,
        );
  return RemoteRepository(source).asBundle();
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
