import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/people.dart';
import '../../features/care_guide/care_guide_screen.dart';
import '../../features/caregiver/caregiver_funeral_screen.dart';
import '../../features/caregiver/caregiver_report_screen.dart';
import '../../features/caregiver/caregiver_tasks_screen.dart';
import '../../features/caregiver/caregiver_today_screen.dart';
import '../../features/caregiver/shared_wishes_screen.dart';
import '../../features/clinician/alerts_screen.dart';
import '../../features/clinician/clinic_patient_detail_screen.dart';
import '../../features/clinician/clinic_patients_screen.dart';
import '../../features/clinician/nursing_notes_screen.dart';
import '../../features/demo_admin/demo_admin_screen.dart';
import '../../features/legacy/documents_screen.dart';
import '../../features/legacy/insurance_screen.dart';
import '../../features/legacy/last_will_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/onboarding/role_select_screen.dart';
import '../../features/organizer/organizer_request_detail_screen.dart';
import '../../features/organizer/organizer_requests_screen.dart';
import '../../features/patient_home/patient_home_screen.dart';
import '../../features/patient_home/patient_more_screen.dart';
import '../../features/symptoms/symptom_form_screen.dart';
import '../../features/symptoms/symptoms_screen.dart';
import '../../features/treatment/treatment_screen.dart';
import '../../features/wishes/contacts_sharing_screen.dart';
import '../../features/wishes/funeral_screen.dart';
import '../../features/wishes/living_will_screen.dart';
import '../../features/wishes/values_conversation_screen.dart';
import '../../features/wishes/wishes_hub_screen.dart';
import '../demo/demo_session.dart';
import '../widgets/role_shell.dart';

final _patientNav = [
  ShellDestination((l) => l.navHome, Icons.home_outlined, '/patient/home'),
  ShellDestination(
    (l) => l.navWishes,
    Icons.favorite_outline,
    '/patient/wishes',
  ),
  ShellDestination(
    (l) => l.navSymptoms,
    Icons.monitor_heart_outlined,
    '/patient/symptoms',
  ),
  ShellDestination(
    (l) => l.navTreatment,
    Icons.medication_outlined,
    '/patient/treatment',
  ),
  ShellDestination(
    (l) => l.navMore,
    Icons.menu_book_outlined,
    '/patient/guide',
  ),
];

final _caregiverNav = [
  ShellDestination((l) => l.navToday, Icons.today_outlined, '/caregiver/today'),
  ShellDestination((l) => l.navReport, Icons.edit_note, '/caregiver/report'),
  ShellDestination(
    (l) => l.navWishes,
    Icons.favorite_outline,
    '/caregiver/shared-wishes',
  ),
  ShellDestination((l) => l.navTasks, Icons.checklist, '/caregiver/tasks'),
  ShellDestination(
    (l) => l.navGuide,
    Icons.menu_book_outlined,
    '/caregiver/guide',
  ),
];

final _clinicNav = [
  ShellDestination(
    (l) => l.navPatients,
    Icons.people_outline,
    '/clinic/patients',
  ),
  ShellDestination(
    (l) => l.navAlerts,
    Icons.notifications_outlined,
    '/clinic/alerts',
  ),
  ShellDestination(
    (l) => l.navNotes,
    Icons.description_outlined,
    '/clinic/notes',
  ),
];

UserRole? _roleForPath(String path) {
  if (path.startsWith('/patient')) return UserRole.patient;
  if (path.startsWith('/caregiver')) return UserRole.caregiver;
  if (path.startsWith('/clinic')) return UserRole.clinician;
  if (path.startsWith('/organizer')) return UserRole.organizer;
  if (path.startsWith('/demo-admin')) return UserRole.admin;
  return null;
}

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
      final session = ref.read(sessionProvider);
      final path = state.uri.path;
      if (!session.onboardingDone) {
        return path == '/onboarding' ? null : '/onboarding';
      }
      final user = session.user;
      if (user == null) {
        return (path == '/role-select' || path == '/onboarding')
            ? null
            : '/role-select';
      }
      if (path == '/') return homeRouteFor(user.role);
      final needed = _roleForPath(path);
      if (needed != null && needed != user.role) return homeRouteFor(user.role);
      return null;
    },
    routes: [
      _r('/', (_) => const SizedBox.shrink()),
      _r('/onboarding', (_) => const OnboardingScreen()),
      _r('/role-select', (_) => const RoleSelectScreen()),
      ShellRoute(
        builder: (_, _, child) => RoleShell(
          role: UserRole.patient,
          destinations: _patientNav,
          child: child,
        ),
        routes: [
          _r('/patient/home', (_) => const PatientHomeScreen()),
          _r('/patient/wishes', (_) => const WishesHubScreen(), [
            _r('values', (_) => const ValuesConversationScreen()),
            _r('living-will', (_) => const LivingWillScreen()),
            _r('funeral', (_) => const FuneralScreen()),
            _r('contacts', (_) => const ContactsSharingScreen()),
            _r('documents', (_) => const DocumentsScreen()),
            _r('insurance', (_) => const InsuranceScreen()),
            _r('last-will', (_) => const LastWillScreen()),
          ]),
          _r('/patient/symptoms', (_) => const SymptomsScreen(), [
            _r('new', (_) => const SymptomFormScreen()),
          ]),
          _r('/patient/treatment', (_) => const TreatmentScreen()),
          _r('/patient/guide', (_) => const PatientMoreScreen(), [
            _r('articles', (_) => const CareGuideScreen()),
          ]),
        ],
      ),
      ShellRoute(
        builder: (_, _, child) => RoleShell(
          role: UserRole.caregiver,
          destinations: _caregiverNav,
          child: child,
        ),
        routes: [
          _r('/caregiver/today', (_) => const CaregiverTodayScreen()),
          _r('/caregiver/report', (_) => const CaregiverReportScreen()),
          _r('/caregiver/shared-wishes', (_) => const SharedWishesScreen(), [
            _r('documents', (_) => const DocumentsScreen()),
            _r('insurance', (_) => const InsuranceScreen()),
          ]),
          _r('/caregiver/tasks', (_) => const CaregiverTasksScreen(), [
            _r('funeral', (_) => const CaregiverFuneralScreen()),
          ]),
          _r(
            '/caregiver/after-death',
            (_) => const CaregiverTasksScreen(afterDeathFocus: true),
          ),
          _r('/caregiver/guide', (_) => const CareGuideScreen()),
        ],
      ),
      ShellRoute(
        builder: (_, _, child) => RoleShell(
          role: UserRole.clinician,
          destinations: _clinicNav,
          child: child,
        ),
        routes: [
          _r('/clinic/patients', (_) => const ClinicPatientsScreen(), [
            _r(
              ':id',
              (s) =>
                  ClinicPatientDetailScreen(patientId: s.pathParameters['id']!),
            ),
          ]),
          _r('/clinic/alerts', (_) => const AlertsScreen()),
          _r(
            '/clinic/notes',
            (s) => NursingNotesScreen(
              patientId: s.uri.queryParameters['patientId'],
            ),
          ),
        ],
      ),
      _r('/organizer/requests', (_) => const OrganizerRequestsScreen(), [
        _r(
          ':id',
          (s) =>
              OrganizerRequestDetailScreen(requestId: s.pathParameters['id']!),
        ),
      ]),
      _r('/demo-admin', (_) => const DemoAdminScreen()),
    ],
  );
});
