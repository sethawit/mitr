import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mitr/core/routing/app_router.dart';
import 'package:mitr/core/session/session.dart';
import 'package:mitr/data/mock/mock_repository.dart';
import 'package:mitr/data/mock/seed.dart';
import 'package:mitr/data/models/funeral.dart';

import 'helpers.dart';

const publicRoutes = [
  '/welcome',
  '/intro',
  '/talk',
  '/signup',
  '/join',
  '/signin',
  '/forgot',
];

const patientRoutes = [
  '/home',
  '/plan',
  '/plan/talk',
  '/plan/living-will',
  '/plan/funeral',
  '/plan/funeral/pay',
  '/plan/documents',
  '/plan/therapy',
  '/plan/therapy/t/th-01',
  '/plan/therapy/pay/tp-none',
  '/settings',
  '/settings/family',
];

const familyRoutes = ['/family', '/settings'];

void main() {
  tearDown(() => Intl.defaultLocale = 'th');

  for (final lang in const ['th', 'en']) {
    for (final size in const [Size(390, 844), Size(1366, 900)]) {
      testWidgets(
        'every route renders without errors at ${size.width.toInt()}px ($lang)',
        (tester) async {
          final store = MockStore.memory();
          final repo = MockRepository(
            store,
            accountId: DemoIds.patientAccount,
            latency: Duration.zero,
          );
          await repo.saveOrder('chiang_mai', {
            VendorKind.temple: 'tp-02',
            VendorKind.coffin: 'cf-02',
            VendorKind.flower: 'fl-02',
            VendorKind.food: 'fd-02',
          });
          await repo.agePlan(5);
          final (_, c) = await pumpApp(
            tester,
            size: size,
            store: store,
            prefs: {
              'mitr_locale': lang,
              'mitr_onboarding_draft':
                  '{"role":"patient","answers":[],"planReady":true}',
            },
          );
          final GoRouter router = c.read(routerProvider);

          final cutOff = <String>[];
          Future<void> visit(String path) async {
            router.go(path);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: path);
            expect(router.state.uri.toString(), path, reason: 'redirected');
            expect(find.byType(Scaffold), findsWidgets, reason: path);
            for (final title in tester.renderObjectList<RenderParagraph>(
              find.descendant(
                of: find.byType(NavigationToolbar),
                matching: find.byType(RichText),
              ),
            )) {
              if (title.didExceedMaxLines) cutOff.add(path);
            }
          }

          for (final p in publicRoutes) {
            await visit(p);
          }
          await signInAs(tester, c, store, DemoIds.patientAccount);
          for (final p in patientRoutes) {
            await visit(p);
          }
          c.read(sessionProvider.notifier).signOut();
          await tester.pumpAndSettle();
          await signInAs(tester, c, store, DemoIds.familyAccount);
          for (final p in familyRoutes) {
            await visit(p);
          }
          expect(cutOff, isEmpty, reason: 'app bar titles cut off');
        },
      );
    }
  }

  testWidgets('guards send each account to its own home', (tester) async {
    final (store, c) = await pumpApp(tester);
    final GoRouter router = c.read(routerProvider);
    expect(router.state.uri.toString(), '/welcome');
    router.go('/home');
    await tester.pumpAndSettle();
    expect(router.state.uri.toString(), '/welcome');

    await signInAs(tester, c, store, DemoIds.familyAccount);
    expect(router.state.uri.toString(), '/family');
    for (final p in ['/home', '/plan/documents', '/settings/family']) {
      router.go(p);
      await tester.pumpAndSettle();
      expect(router.state.uri.toString(), '/family', reason: p);
    }
  });
}
