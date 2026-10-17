import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock/seed.dart';
import '../../data/models/people.dart';
import '../providers.dart';

/// DEMO persona switcher state. Never treated as backend permission.
class DemoSession {
  const DemoSession({this.user, this.onboardingDone = false});

  final DemoUser? user;
  final bool onboardingDone;
}

class SessionNotifier extends Notifier<DemoSession> {
  static const _roleKey = 'mitr_demo_role';
  static const _onboardKey = 'mitr_onboarding_done';

  @override
  DemoSession build() {
    final prefs = ref.watch(prefsProvider);
    final role = prefs.getString(_roleKey);
    return DemoSession(
      onboardingDone: prefs.getBool(_onboardKey) ?? false,
      user: role == null ? null : demoUserFor(UserRole.fromName(role)),
    );
  }

  void completeOnboarding() {
    ref.read(prefsProvider).setBool(_onboardKey, true);
    state = DemoSession(user: state.user, onboardingDone: true);
  }

  void switchRole(UserRole role) {
    ref.read(prefsProvider).setString(_roleKey, role.name);
    state = DemoSession(user: demoUserFor(role), onboardingDone: true);
  }

  void signOut() {
    ref.read(prefsProvider).remove(_roleKey);
    state = DemoSession(onboardingDone: state.onboardingDone);
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, DemoSession>(
  SessionNotifier.new,
);

/// Current persona; screens are only reachable when one is selected.
final currentUserProvider = Provider<DemoUser>((ref) {
  final user = ref.watch(sessionProvider).user;
  if (user == null) throw StateError('No demo persona selected');
  return user;
});

String homeRouteFor(UserRole role) => switch (role) {
  UserRole.patient => '/patient/home',
  UserRole.caregiver => '/caregiver/today',
  UserRole.clinician => '/clinic/patients',
  UserRole.organizer => '/organizer/requests',
  UserRole.admin => '/demo-admin',
};
