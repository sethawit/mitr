import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/account.dart';
import '../../data/models/chat.dart';
import '../../data/models/preparation.dart';
import '../providers.dart';

/// The signed-in account and its token, remembered across restarts.
class SessionNotifier extends Notifier<AuthSession?> {
  static const _key = 'mitr_session';

  @override
  AuthSession? build() {
    final raw = ref.watch(prefsProvider).getString(_key);
    if (raw == null) return null;
    try {
      return AuthSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  void signIn(AuthSession session) {
    ref.read(prefsProvider).setString(_key, jsonEncode(session.toJson()));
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
