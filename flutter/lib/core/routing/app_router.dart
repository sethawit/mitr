import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/forgot_password_screen.dart';
import '../../features/care/care_hub_screen.dart';
import '../../features/care/legacy_screens.dart';
import '../../features/care/tasks_screen.dart';
import '../../features/care/wishes_screen.dart';
import '../../features/chat/chat_screen.dart';
import '../../features/auth/sign_in_screen.dart';
import '../../features/auth/sign_up_screen.dart';
import '../../features/documents/documents_screen.dart';
import '../../features/family/family_home_screen.dart';
import '../../features/funeral/funeral_screen.dart';
import '../../features/funeral/payment_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/living_will/living_will_screen.dart';
import '../../features/onboarding/respect_screen.dart';
import '../../features/onboarding/welcome_screen.dart';
import '../../features/plan/plan_screen.dart';
import '../../features/settings/family_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/therapy/therapy_book_screen.dart';
import '../../features/therapy/therapy_screen.dart';
import '../session/session.dart';
import '../widgets/common.dart';

final _patientNav = [
  ShellDestination((l) => l.navHome, Icons.home_outlined, '/home'),
  ShellDestination((l) => l.navPlan, Icons.checklist, '/plan'),
  ShellDestination((l) => l.navFamily, Icons.family_restroom, '/care'),
  ShellDestination((l) => l.navSettings, Icons.settings_outlined, '/settings'),
];

final _familyNav = [
  ShellDestination((l) => l.navHome, Icons.home_outlined, '/family'),
  ShellDestination((l) => l.tasksTitle, Icons.task_alt, '/care/tasks'),
  ShellDestination((l) => l.navSettings, Icons.settings_outlined, '/settings'),
];

/// Reachable before sign-in.
const _publicPaths = {
  '/welcome',
  '/intro',
  '/talk',
  '/signup',
  '/join',
  '/signin',
  '/forgot',
};

bool _patientOnly(String path) =>
    path.startsWith('/home') ||
    path.startsWith('/plan') ||
    path == '/care' ||
    path.startsWith('/settings/family');

GoRoute _r(
  String path,
  Widget Function(GoRouterState s) b, [
  List<RouteBase> routes = const [],
]) => GoRoute(path: path, builder: (_, s) => b(s), routes: routes);

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final path = state.uri.path;
      final account = ref.read(sessionProvider)?.account;
      if (account == null) {
        if (_publicPaths.contains(path)) return null;
        // Back to sign-up with the plan below once the result was seen.
        return ref.read(draftProvider).planReady ? '/signup' : '/welcome';
      }
      final home = account.isPatient ? '/home' : '/family';
      if (path == '/' || _publicPaths.contains(path)) return home;
      if (account.isPatient && path.startsWith('/family')) return home;
      if (!account.isPatient && _patientOnly(path)) return home;
      return null;
    },
    routes: [
      _r('/', (_) => const SizedBox.shrink()),
      _r('/welcome', (_) => const WelcomeScreen()),
      _r('/intro', (_) => const RespectScreen()),
      _r('/talk', (_) => const ChatScreen()),
      _r('/signup', (_) => const SignUpScreen()),
      _r('/join', (_) => const SignUpScreen(family: true)),
      _r('/signin', (_) => const SignInScreen()),
      _r('/forgot', (_) => const ForgotPasswordScreen()),
      ShellRoute(
        builder: (context, state, child) => Consumer(
          builder: (context, wref, _) {
            // On sign-out this rebuilds before the redirect lands; dropping
            // the screens keeps them from reading a missing account.
            final account = wref.watch(sessionProvider)?.account;
            if (account == null) return const SizedBox.shrink();
            return AppShell(
              destinations: account.isPatient ? _patientNav : _familyNav,
              location: state.uri.path,
              onSelect: context.go,
              child: child,
            );
          },
        ),
        routes: [
          _r('/home', (_) => const HomeScreen()),
          _r('/plan', (_) => const PlanScreen(), [
            _r('talk', (_) => const ChatScreen(signedIn: true)),
            _r('living-will', (_) => const LivingWillScreen()),
            _r('funeral', (_) => const FuneralScreen(), [
              _r('pay', (_) => const PaymentScreen()),
            ]),
            _r('documents', (_) => const DocumentsScreen()),
            _r('therapy', (_) => const TherapyScreen(), [
              _r(
                't/:id',
                (s) => TherapyBookScreen(therapistId: s.pathParameters['id']!),
              ),
              _r(
                'pay/:planId',
                (s) => TherapyPayScreen(planId: s.pathParameters['planId']!),
              ),
            ]),
          ]),
          _r('/family', (_) => const FamilyHomeScreen()),
          _r('/care', (_) => const CareHubScreen(), [
            _r('tasks', (_) => const TasksScreen()),
            _r('activity', (_) => const ActivityScreen()),
            _r('vault', (_) => const DocumentsScreen()),
            _r('wishes', (_) => const WishesScreen()),
            _r('memorial', (_) => const MemorialScreen()),
            _r('for-you', (_) => const ForYouScreen()),
          ]),
          _r('/settings', (_) => const SettingsScreen(), [
            _r('family', (_) => const FamilyScreen()),
          ]),
        ],
      ),
    ],
  );
});
