import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/account.dart';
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

/// What someone did before signing up: who they are and their answers so
/// far. Kept so they come back to the same place, and handed to sign-up so
/// the plan they saw is the plan they keep.
class OnboardingDraft {
  const OnboardingDraft({
    this.role,
    this.answers = const [],
    this.planReady = false,
  });

  final AccountRole? role;
  final List<PrepAnswer> answers;

  /// The patient reached the result; next launch goes to sign-up with the
  /// plan below.
  final bool planReady;

  factory OnboardingDraft.fromJson(Map<String, dynamic> j) => OnboardingDraft(
    role: j['role'] == null ? null : AccountRole.fromName(j['role'] as String),
    answers: [
      for (final a in (j['answers'] as List? ?? const []))
        PrepAnswer.fromJson(a as Map<String, dynamic>),
    ],
    planReady: j['planReady'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'role': role?.name,
    'answers': answers.map((a) => a.toJson()).toList(),
    'planReady': planReady,
  };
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

  void setRole(AccountRole role) =>
      _set(OnboardingDraft(role: role, answers: state.answers));

  void setAnswers(List<PrepAnswer> answers) =>
      _set(OnboardingDraft(role: state.role, answers: answers));

  void markPlanReady() => _set(
    OnboardingDraft(role: state.role, answers: state.answers, planReady: true),
  );

  void clear() {
    ref.read(prefsProvider).remove(_key);
    state = const OnboardingDraft();
  }
}

final draftProvider = NotifierProvider<DraftNotifier, OnboardingDraft>(
  DraftNotifier.new,
);

/// The next question (or the finished plan) for the draft answers.
final draftStepProvider = FutureProvider<PrepStep>((ref) {
  final answers = ref.watch(draftProvider.select((d) => d.answers));
  return ref.watch(reposProvider).preparation.next(answers);
});
