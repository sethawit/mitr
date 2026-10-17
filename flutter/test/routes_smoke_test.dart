import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mitr/app.dart';
import 'package:mitr/core/demo/demo_session.dart';
import 'package:mitr/core/providers.dart';
import 'package:mitr/core/routing/app_router.dart';
import 'package:mitr/data/mock/mock_repository.dart';
import 'package:mitr/data/mock/seed.dart';
import 'package:mitr/data/models/people.dart';
import 'package:shared_preferences/shared_preferences.dart';

const routes = {
  UserRole.patient: [
    '/patient/home',
    '/patient/wishes',
    '/patient/wishes/values',
    '/patient/wishes/living-will',
    '/patient/wishes/funeral',
    '/patient/wishes/contacts',
    '/patient/wishes/documents',
    '/patient/wishes/insurance',
    '/patient/wishes/last-will',
    '/patient/symptoms',
    '/patient/symptoms/new',
    '/patient/treatment',
    '/patient/guide',
    '/patient/guide/articles',
  ],
  UserRole.caregiver: [
    '/caregiver/today',
    '/caregiver/report',
    '/caregiver/shared-wishes',
    '/caregiver/shared-wishes/documents',
    '/caregiver/shared-wishes/insurance',
    '/caregiver/tasks',
    '/caregiver/tasks/funeral',
    '/caregiver/after-death',
    '/caregiver/guide',
  ],
  UserRole.clinician: [
    '/clinic/patients',
    '/clinic/patients/pt-001',
    '/clinic/patients/pt-002',
    '/clinic/alerts',
    '/clinic/notes?patientId=pt-001',
  ],
  UserRole.organizer: ['/organizer/requests'],
  UserRole.admin: ['/demo-admin'],
};

void main() {
  tearDown(() => Intl.defaultLocale = 'th');

  for (final lang in const ['th', 'en']) {
    for (final size in const [Size(390, 844), Size(1366, 900)]) {
      testWidgets(
        'every route renders without errors at ${size.width.toInt()}px ($lang)',
        (tester) async {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(disableAnimations: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          SharedPreferences.setMockInitialValues({
            'mitr_onboarding_done': true,
            'mitr_locale': lang,
          });
          final prefs = await SharedPreferences.getInstance();
          final store = MockStore.memory();
          // Exercise after-death and funeral request states too.
          final repo = MockRepository(store, latency: Duration.zero);
          await repo.updateAccess(
            DemoIds.patient,
            DemoIds.caregiver,
            ShareScope.values.toSet(),
          );
          await repo.simulateVerifiedDeath(DemoIds.patient);
          await repo.createRequest(
            DemoIds.patient,
            DemoIds.organizer,
            demoUserFor(UserRole.caregiver),
          );

          await tester.pumpWidget(
            ProviderScope(
              retry: (_, _) => null,
              overrides: [
                prefsProvider.overrideWithValue(prefs),
                mockStoreProvider.overrideWithValue(store),
                mockLatencyProvider.overrideWithValue(Duration.zero),
              ],
              child: const MitrApp(),
            ),
          );
          await tester.pumpAndSettle();
          final container = ProviderScope.containerOf(
            tester.element(find.byType(MitrApp)),
          );
          final GoRouter router = container.read(routerProvider);

          final requestId = store.state.requests.single.id;
          for (final entry in {
            ...routes,
            UserRole.organizer: [
              ...routes[UserRole.organizer]!,
              '/organizer/requests/$requestId',
            ],
          }.entries) {
            container.read(sessionProvider.notifier).switchRole(entry.key);
            for (final path in entry.value) {
              router.go(path);
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull, reason: path);
              expect(
                router.state.uri.toString(),
                path,
                reason: 'redirected away from $path',
              );
              expect(find.byType(Scaffold), findsWidgets, reason: path);
            }
          }
        },
      );
    }
  }
}
