import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/forgot_password_screen.dart';
import '../../features/care/care_hub_screen.dart';
import '../../features/care/legacy_screens.dart';
import '../../features/care/tasks_screen.dart';
import '../../features/care/wishes_screen.dart';
import '../../features/chat/chat_screen.dart';
import '../../features/circle/situation_screens.dart';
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
import '../../features/rights/rights_screen.dart';
import '../../features/onboarding/guide_screen.dart';
import '../../features/onboarding/welcome_screen.dart';
import '../../features/plan/plan_screen.dart';
import '../../features/settings/family_screen.dart';
import '../../features/settings/notifications_screen.dart';
import '../../features/settings/privacy_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/therapy/therapy_book_screen.dart';
import '../../features/therapy/therapy_screen.dart';
import '../../theme/app_theme.dart';
import '../providers.dart';
import '../session/session.dart';
import '../widgets/common.dart';

/// The three things Mitr helps with, after the "start here" page.
final _individualNav = [
  ShellDestination((l) => l.navHome, Icons.home_outlined, '/home'),
  ShellDestination((l) => l.navWishes, Icons.favorite_border, '/plan'),
  ShellDestination(
    (l) => l.navFuneral,
    Icons.local_florist_outlined,
    '/funeral',
  ),
  ShellDestination((l) => l.navFamily, Icons.family_restroom, '/care'),
];

final _familyNav = [
  ShellDestination((l) => l.navHome, Icons.home_outlined, '/family'),
  ShellDestination((l) => l.navFamily, Icons.family_restroom, '/members'),
];

/// With CIRCLE_NAV: what matters now, the people helping, my own records.
final _circleNav = [
  ShellDestination((l) => l.navHome, Icons.home_outlined, '/home'),
  ShellDestination((l) => l.navCircle, Icons.groups_outlined, '/family'),
  ShellDestination((l) => l.navSpace, Icons.lock_outline, '/space'),
];

/// Paths from before the three tabs, still found in links and notices.
const _moved = {
  '/plan/funeral': '/funeral',
  '/plan/therapy': '/care/therapy',
  '/plan/documents': '/care/vault',
  '/settings/family': '/care/members',
};

/// Reachable before sign-in.
const _publicPaths = {'/welcome', '/signup', '/join', '/signin', '/forgot'};

GoRoute _r(
  String path,
  Widget Function(GoRouterState s) b, [
  List<RouteBase> routes = const [],
]) => GoRoute(path: path, builder: (_, s) => b(s), routes: routes);

/// A tab's root page. Switching tabs fades through instead of sliding, so
/// the slide stays the cue for going deeper and coming back.
GoRoute _tab(
  String path,
  Widget Function(GoRouterState s) b, [
  List<RouteBase> routes = const [],
]) => GoRoute(
  path: path,
  routes: routes,
  pageBuilder: (context, s) => CustomTransitionPage(
    key: s.pageKey,
    child: b(s),
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder: (context, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: ScaleTransition(
        scale: Tween(
          begin: 0.985,
          end: 1.0,
        ).animate(CurvedAnimation(parent: animation, curve: motionCurve)),
        child: child,
      ),
    ),
  ),
);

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
      final circleNav = ref.read(configProvider).circleNav;
      if (account == null) {
        // The guide is open signed out but kept out of _publicPaths, which
        // send a signed-in person home; Settings still opens it.
        if (_publicPaths.contains(path) || path == '/guide') return null;
        if (circleNav && path.startsWith('/start/')) return null;
        return '/welcome';
      }
      if (account.consentNeeded) return path == '/consent' ? null : '/consent';
      if (path == '/consent') return '/';
      final home = !circleNav && ref.read(viewProvider) == AppView.family
          ? '/family'
          : '/home';
      if (path == '/' || _publicPaths.contains(path)) return home;
      for (final MapEntry(key: from, value: to) in _moved.entries) {
        if (path == from || path.startsWith('$from/')) {
          return to + path.substring(from.length);
        }
      }
      if (path == '/home' && !circleNav && !ref.read(guideSeenProvider)) {
        return '/guide';
      }
      return null;
    },
    routes: [
      _r('/', (_) => const SizedBox.shrink()),
      _r('/welcome', (_) => const WelcomeScreen()),
      _r('/signup', (_) => const SignUpScreen()),
      _r('/join', (_) => const SignUpScreen(family: true)),
      _r('/signin', (_) => const SignInScreen()),
      _r('/forgot', (_) => const ForgotPasswordScreen()),
      _r('/consent', (_) => const ConsentGateScreen()),
      _r('/notifications', (_) => const NotificationsScreen()),
      _r('/assistant', (_) => const AssistantScreen()),
      _r('/guide', (_) => const GuideScreen()),
      GoRoute(
        path: '/start/:situation',
        redirect: (_, s) =>
            Situation.values.asNameMap()[s.pathParameters['situation']] == null
            ? '/welcome'
            : null,
        builder: (_, s) => StartScreen(
          situation: Situation.values.byName(s.pathParameters['situation']!),
        ),
      ),
      ShellRoute(
        builder: (context, state, child) => Consumer(
          builder: (context, wref, _) {
            // On sign-out this rebuilds before the redirect lands; dropping
            // the screens keeps them from reading a missing account.
            final account = wref.watch(sessionProvider)?.account;
            if (account == null) return const SizedBox.shrink();
            return AppShell(
              destinations: wref.watch(configProvider).circleNav
                  ? _circleNav
                  : wref.watch(viewProvider) == AppView.family
                  ? _familyNav
                  : _individualNav,
              location: state.uri.path,
              onSelect: context.go,
              child: child,
            );
          },
        ),
        routes: [
          _tab(
            '/home',
            (_) => ref.read(configProvider).circleNav
                ? const TabView(
                    view: AppView.individual,
                    child: CircleHomeScreen(),
                  )
                : const HomeScreen(),
          ),
          _tab(
            '/space',
            (_) =>
                const TabView(view: AppView.individual, child: MySpaceScreen()),
          ),
          _tab('/plan', (_) => const PlanScreen(), [
            _r('talk', (_) => const ChatScreen()),
            _r('living-will', (_) => const LivingWillScreen()),
            _r('rights', (_) => const RightsScreen()),
            _r('wishes', (_) => const WishesScreen()),
          ]),
          _tab('/funeral', (_) => const FuneralScreen(), [
            _r('pay', (_) => const PaymentScreen()),
          ]),
          _tab(
            '/family',
            (_) => ref.read(configProvider).circleNav
                ? const TabView(
                    view: AppView.family,
                    child: FamilyDashboardScreen(),
                  )
                : const FamilyDashboardScreen(),
          ),
          _tab('/members', (_) => const FamilyScreen()),
          _tab('/family-insurance', (_) => const FamilyInsuranceScreen()),
          _tab('/protection', (_) => const ProtectionScreen(), [
            _r('new', (_) => const PolicyScreen()),
            _r('analysis', (_) => const AnalysisScreen()),
            GoRoute(
              path: ':id',
              builder: (_, st) =>
                  PolicyScreen(policyId: st.pathParameters['id']),
            ),
          ]),
          _tab('/market', (_) => const MarketScreen(), [
            _r('requests', (_) => const InquiriesScreen()),
          ]),
          _tab('/support', (_) => const SupportScreen()),
          _tab('/claims', (_) => const ClaimsScreen()),
          _tab('/goal', (_) => const GoalScreen()),
          _tab('/care', (_) => const CareHubScreen(), [
            _r('members', (_) => const FamilyScreen()),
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
            _r('tasks', (_) => const TasksScreen()),
            _r('activity', (_) => const ActivityScreen()),
            _r('vault', (_) => const DocumentsScreen()),
            _r('wishes', (_) => const WishesScreen()),
            _r('memorial', (_) => const MemorialScreen()),
            _r('for-you', (_) => const ForYouScreen()),
          ]),
          _tab('/settings', (_) => const SettingsScreen(), [
            _r('privacy', (_) => const PrivacyScreen()),
          ]),
        ],
      ),
    ],
  );
});
