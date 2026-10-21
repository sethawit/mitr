import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/models/account.dart';
import '../../data/models/chat.dart';
import '../../data/models/preparation.dart';
import '../../data/mock/mock_store.dart';
import '../providers.dart';

/// Holds the session token. The app keeps it in the platform keychain or
/// keystore ([SecureTokenStore]); tests keep it in memory.
class TokenStore {
  TokenStore([this._token]);

  String? _token;
  String? get token => _token;

  void write(String? token) => _token = token;
}

class SecureTokenStore extends TokenStore {
  SecureTokenStore._(super.token);

  static const _storage = FlutterSecureStorage();
  static const _key = 'mitr_token';

  /// Reads the stored token once, so the session can be built synchronously.
  static Future<SecureTokenStore> open() async {
    try {
      return SecureTokenStore._(await _storage.read(key: _key));
    } catch (_) {
      return SecureTokenStore._(null);
    }
  }

  @override
  void write(String? token) {
    super.write(token);
    final saved = token == null
        ? _storage.delete(key: _key)
        : _storage.write(key: _key, value: token);
    // A failed write only means signing in again after a restart.
    unawaited(saved.catchError((_) {}));
  }
}

final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());

/// The signed-in account and its token, remembered across restarts. The
/// account sits in preferences; the token only in [TokenStore].
class SessionNotifier extends Notifier<AuthSession?> {
  static const _key = 'mitr_session';

  @override
  AuthSession? build() {
    final prefs = ref.watch(prefsProvider);
    final tokens = ref.watch(tokenStoreProvider);
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      final saved = jsonDecode(raw) as Map<String, dynamic>;
      // Sessions saved by earlier versions kept the token here; move it once.
      if (saved['token'] case final String old) {
        tokens.write(old);
        prefs.setString(_key, jsonEncode({'account': saved['account']}));
      }
      final token = tokens.token;
      if (token == null) return null;
      final session = AuthSession(
        account: Account.fromJson(saved['account'] as Map<String, dynamic>),
        token: token,
      );
      // A sign-in from the other mode (a real account in a mock build, or a
      // demo person in a live one) has nothing to read: start signed out.
      final demo = session.token.startsWith(MockStore.tokenPrefix);
      if (demo != (ref.watch(mockStoreProvider) != null)) {
        prefs.remove(_key);
        return null;
      }
      return session;
    } catch (_) {
      return null;
    }
  }

  void signIn(AuthSession session) {
    ref.read(tokenStoreProvider).write(session.token);
    ref
        .read(prefsProvider)
        .setString(_key, jsonEncode({'account': session.account.toJson()}));
    state = session;
  }

  /// Keeps the stored account in step with the server (who shares with me
  /// changes over time; older apps stored less).
  void refresh(Account account) {
    final s = state;
    if (s == null) return;
    signIn(AuthSession(account: account, token: s.token));
  }

  void signOut() {
    ref.read(tokenStoreProvider).write(null);
    ref.read(prefsProvider).remove(_key);
    state = null;
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, AuthSession?>(
  SessionNotifier.new,
);

/// The signed-in account; null once signed out. Screens behind sign-in may
/// use `!`: the shell removes them before they rebuild without an account.
final accountProvider = Provider<Account?>(
  (ref) => ref.watch(sessionProvider)?.account,
);

/// The planning conversation in progress (Life Planning, "Prepare my
/// future"), kept so the person comes back to the same place until they
/// save it as their plan.
class OnboardingDraft {
  const OnboardingDraft({this.chat = const ChatState()});

  final ChatState chat;

  /// The structured answers the plan is built from.
  List<PrepAnswer> get answers => chat.slots;

  factory OnboardingDraft.fromJson(Map<String, dynamic> j) => OnboardingDraft(
    chat: j['chat'] is Map<String, dynamic>
        ? ChatState.fromJson(j['chat'] as Map<String, dynamic>)
        : const ChatState(),
  );

  Map<String, dynamic> toJson() => {'chat': chat.toJson()};
}

class DraftNotifier extends Notifier<OnboardingDraft> {
  static const _key = 'mitr_onboarding_draft';

  @override
  OnboardingDraft build() {
    final raw = ref.watch(prefsProvider).getString(_key);
    if (raw == null) return const OnboardingDraft();
    try {
      return OnboardingDraft.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const OnboardingDraft();
    }
  }

  void _set(OnboardingDraft d) {
    ref.read(prefsProvider).setString(_key, jsonEncode(d.toJson()));
    state = d;
  }

  void setChat(ChatState chat) => _set(OnboardingDraft(chat: chat));

  void clear() {
    ref.read(prefsProvider).remove(_key);
    state = const OnboardingDraft();
  }
}

final draftProvider = NotifierProvider<DraftNotifier, OnboardingDraft>(
  DraftNotifier.new,
);
