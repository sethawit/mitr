import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitr/app.dart';
import 'package:mitr/core/providers.dart';
import 'package:mitr/core/routing/app_router.dart';
import 'package:mitr/core/widgets/common.dart';
import 'package:mitr/data/mock/mock_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _snapshot = File('assets/demo/snapshot.json').readAsStringSync();

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

void main() {
  Future<ProviderContainer> open(
    WidgetTester tester,
    String who, {
    Map<String, Object> prefs = const {},
    void Function(Map<String, dynamic> data)? seed,
  }) async {
    tester.view.physicalSize = const Size(1125, 2436);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final data = jsonDecode(_snapshot) as Map<String, dynamic>;
    seed?.call(data);
    SharedPreferences.setMockInitialValues({
      'mitr_locale': 'en',
      'mitr_guide_seen': true,
      'mitr_session': jsonEncode({
        'account': data['people'][who]['account'],
        'token': '${MockStore.tokenPrefix}$who',
      }),
      ...prefs,
    });
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        prefsProvider.overrideWithValue(await SharedPreferences.getInstance()),
        mockStoreProvider.overrideWithValue(MockStore(data)),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const MitrApp()),
    );
    await settle(tester);
    return container;
  }

  testWidgets(
    'the owner chooses who opens a file and sees who gains or loses it',
    (tester) async {
      const file = 'file_955c1c463edd92aa';
      const ton = 'fm_55b7724770239ba6';
      final c = await open(
        tester,
        'mali@example.com',
        prefs: {'mitr_view': 'individual'},
      );
      c.read(routerProvider).go('/care/vault');
      await settle(tester);
      expect(
        find.textContaining('Everyone with document access'),
        findsWidgets,
      );
      await tester.tap(find.byKey(const Key('file-share-$file')));
      await settle(tester);
      String impact() => tester
          .widget<InfoBanner>(find.byKey(const Key('file-share-impact')))
          .text;
      expect(impact(), 'ฟ้า ใจงาม will be able to open it.');

      await tester.tap(find.byKey(const Key('audience-selected')));
      await settle(tester);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('file-share-save')))
            .onPressed,
        isNull,
        reason: 'choosing "people I choose" needs someone chosen',
      );
      expect(
        find.byKey(const Key('share-with-fm_92c49773ee9a1a27')),
        findsNothing,
        reason: 'only people who joined can be chosen',
      );
      await tester.tap(find.byKey(const Key('share-with-$ton')));
      await settle(tester);
      expect(
        impact(),
        'ต้น ใจงาม will be able to open it. '
        'ฟ้า ใจงาม will no longer be able to open it.',
      );
      await tester.tap(find.byKey(const Key('file-share-save')));
      await settle(tester);
      await tester.enterText(find.byKey(const Key('reauth-password')), 'x');
      await tester.tap(find.byKey(const Key('reauth-confirm')));
      await settle(tester);
      expect(find.byKey(const Key('file-share-impact')), findsNothing);
      final saved = (await c.read(reposProvider).vault.listFiles()).firstWhere(
        (f) => f.id == file,
      );
      expect(saved.audience, 'selected');
      expect(saved.sharedWith, [ton]);
      expect(find.textContaining('Shared with 1'), findsOneWidget);
    },
  );

  for (final (open_, shown) in [(1, true), (0, false)]) {
    testWidgets('a member with $open_ file chosen for them '
        '${shown ? 'gets' : 'gets no'} link to the vault', (tester) async {
      await open(
        tester,
        'fah@example.com',
        prefs: {
          'mitr_view': 'family',
          'mitr_selected_person': 'pt_85e4a803a4314475',
        },
        seed: (data) {
          final view =
              data['responses']['fah@example.com']['en']['pt_85e4a803a4314475']['GET /api/v1/me/family-view']['body']
                  as Map;
          view
            ..['role'] = 'member'
            ..['permissions'] = ['tasks']
            ..['openFiles'] = open_;
        },
      );
      expect(
        find.byKey(const Key('link-/care/vault')),
        shown ? findsOneWidget : findsNothing,
      );
    });
  }
}
