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
import '../../features/assistant/assistant_screen.dart';
import '../../features/hub/hubs.dart';
import '../../features/insurance/analysis_screen.dart';
import '../../features/insurance/claims_screen.dart';
import '../../features/insurance/insurance_screens.dart';
import '../../features/insurance/market_screen.dart';
import '../../features/funeral/funeral_screen.dart';
import '../../features/funeral/payment_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/living_will/living_will_screen.dart';
import '../../features/onboarding/welcome_screen.dart';
import '../../features/plan/plan_screen.dart';
import '../../features/settings/family_screen.dart';
import '../../features/settings/notifications_screen.dart';
import '../../features/settings/privacy_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/therapy/therapy_book_screen.dart';
import '../../features/therapy/therapy_screen.dart';
import '../providers.dart';
import '../session/session.dart';
import '../widgets/common.dart';

final _individualNav = [
  ShellDestination((l) => l.navHome, Icons.home_outlined, '/home'),
  ShellDestination(
    (l) => l.navProtection,
    Icons.shield_outlined,
    '/protection',
  ),
  ShellDestination((l) => l.navMarket, Icons.storefront_outlined, '/market'),
  ShellDestination((l) => l.navLifePlanning, Icons.checklist, '/plan'),
  ShellDestination((l) => l.navSupport, Icons.support_agent, '/support'),
];

final _familyNav = [
  ShellDestination((l) => l.navDashboard, Icons.dashboard_outlined, '/family'),
  ShellDestination((l) => l.navMembers, Icons.family_restroom, '/members'),
  ShellDestination(
    (l) => l.navFamilyInsurance,
    Icons.shield_outlined,
    '/family-insurance',
  ),
  ShellDestination((l) => l.navPlanning, Icons.task_alt, '/care'),
  ShellDestination((l) => l.navSupport, Icons.support_agent, '/support'),
];

/// Reachable before sign-in.
const _publicPaths = {
  '/welcome',
  '/explore',
  '/signup',
  '/join',
  '/signin',
  '/forgot',
};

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
        return '/welcome';
      }
      if (account.consentNeeded) return path == '/consent' ? null : '/consent';
      if (path == '/consent') return '/';
      final home = ref.read(viewProvider) == AppView.family
          ? '/family'
          : '/home';
      if (path == '/' || _publicPaths.contains(path)) return home;
      return null;
    },
    routes: [
      _r('/', (_) => const SizedBox.shrink()),
      _r('/welcome', (_) => const WelcomeScreen()),
      _r('/explore', (_) => const MarketScreen(explore: true)),
      _r('/signup', (_) => const SignUpScreen()),
      _r('/join', (_) => const SignUpScreen(family: true)),
      _r('/signin', (_) => const SignInScreen()),
      _r('/forgot', (_) => const ForgotPasswordScreen()),
      _r('/consent', (_) => const ConsentGateScreen()),
      _r('/notifications', (_) => const NotificationsScreen()),
      _r('/assistant', (_) => const AssistantScreen()),
      ShellRoute(
        builder: (context, state, child) => Consumer(
          builder: (context, wref, _) {
            // On sign-out this rebuilds before the redirect lands; dropping
            // the screens keeps them from reading a missing account.
            final account = wref.watch(sessionProvider)?.account;
            if (account == null) return const SizedBox.shrink();
            return AppShell(
              destinations: wref.watch(viewProvider) == AppView.family
                  ? _familyNav
                  : _individualNav,
              location: state.uri.path,
              onSelect: context.go,
              child: child,
            );
          },
        ),
        routes: [
          _r('/home', (_) => const HomeScreen()),
          _r('/plan', (_) => const PlanScreen(), [
            _r('talk', (_) => const ChatScreen()),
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
          _r('/family', (_) => const FamilyDashboardScreen()),
          _r('/members', (_) => const FamilyScreen()),
          _r('/family-insurance', (_) => const FamilyInsuranceScreen()),
          _r('/protection', (_) => const ProtectionScreen(), [
            _r('new', (_) => const PolicyScreen()),
            _r('analysis', (_) => const AnalysisScreen()),
            GoRoute(
              path: ':id',
              builder: (_, st) =>
                  PolicyScreen(policyId: st.pathParameters['id']),
            ),
          ]),
          _r('/market', (_) => const MarketScreen(), [
            _r('requests', (_) => const InquiriesScreen()),
          ]),
          _r('/support', (_) => const SupportScreen()),
          _r('/claims', (_) => const ClaimsScreen()),
          _r('/goal', (_) => const GoalScreen()),
          _r('/care', (_) => const CareHubScreen(), [
            _r('tasks', (_) => const TasksScreen()),
            _r('activity', (_) => const ActivityScreen()),
            _r('vault', (_) => const DocumentsScreen()),
            _r('wishes', (_) => const WishesScreen()),
            _r('memorial', (_) => const MemorialScreen()),
            _r('for-you', (_) => const ForYouScreen()),
          ]),
          _r('/settings', (_) => const SettingsScreen(), [
            _r('privacy', (_) => const PrivacyScreen()),
          ]),
        ],
      ),
    ],
  );
});
