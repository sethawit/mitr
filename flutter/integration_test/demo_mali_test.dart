// Mali's demo, played on a device or simulator at a watchable pace for
// screen recording:
//   flutter test integration_test/demo_mali_test.dart -d <simulator id>
// Record with `xcrun simctl io booted recordVideo mali.mp4` while it runs.
// Set DEMO_LANG=th for the Thai script (default English).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mitr/app.dart';
import 'package:mitr/core/providers.dart';
import 'package:mitr/core/routing/app_router.dart';
import 'package:mitr/data/mock/mock_repository.dart';
import 'package:mitr/data/mock/seed_en.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _lang = String.fromEnvironment('DEMO_LANG', defaultValue: 'en');

const _script = {
  'en': [
    'Mitr, how can I avoid prolonged suffering and preserve my dignity?',
    "Can I arrange emotional support for my daughter after I'm gone?",
    "Thank you, Mitr. That's a relief. Can you also help plan my funeral "
        'within my budget, with flowers I love?',
  ],
  'th': [
    'มิตร ฉันจะไม่ต้องทรมานนาน และรักษาศักดิ์ศรีได้อย่างไร',
    'ฉันจองคนดูแลใจให้ลูกสาวไว้หลังฉันจากไปได้ไหม',
    'ขอบคุณนะมิตร โล่งใจมาก ช่วยวางแผนงานศพในงบที่มี กับดอกไม้ที่ฉันชอบได้ไหม',
  ],
};

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets("Mali's story", (tester) async {
    await loadSeedOverlay(rootBundle);
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await prefs.setString('mitr_locale', _lang);
    final store = await MockStore.load(prefs);

    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          mockStoreProvider.overrideWithValue(store),
          mockLatencyProvider.overrideWithValue(
            const Duration(milliseconds: 700),
          ),
        ],
        child: const MitrApp(),
      ),
    );

    Future<void> wait(int ms) async {
      final end = DateTime.now().add(Duration(milliseconds: ms));
      while (DateTime.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    Future<void> tap(String key, {int after = 900}) async {
      final f = find.byKey(Key(key));
      await tester.ensureVisible(f);
      await wait(250);
      await tester.tap(f);
      await wait(after);
    }

    Future<void> type(String key, String text) async {
      final f = find.descendant(
        of: find.byKey(Key(key)),
        matching: find.byType(EditableText),
      );
      final target = f.evaluate().isEmpty ? find.byKey(Key(key)) : f;
      await tester.tap(target);
      for (var i = 1; i <= text.length; i++) {
        await tester.enterText(target, text.substring(0, i));
        await tester.pump(const Duration(milliseconds: 45));
      }
      await wait(500);
    }

    await wait(1500);
    // Sign in as Mali.
    await tap('welcome-signin');
    await tap('demo-fill-mali', after: 600);
    await tap('si-submit', after: 2000);

    // Home → Talk to Mitr.
    await tap('home-talk-open', after: 2500);

    for (final line in _script[_lang]!) {
      await type('chat-input', line);
      await tap('chat-send', after: 4500);
    }

    // The therapist Mitr suggested.
    await tester.scrollUntilVisible(
      find.byKey(const Key('open-card-therapist')),
      -300,
      scrollable: find.descendant(
        of: find.byKey(const Key('chat-list')),
        matching: find.byType(Scrollable),
      ),
    );
    await wait(800);
    await tap('open-card-therapist', after: 2000);
    await type('therapy-name', _lang == 'th' ? 'น้องฟ้า' : 'Fah');
    await type('therapy-age', '9');
    await tap('therapy-search', after: 2500);
    await tap('therapist-th-01', after: 2500);
    final scroll = find.byType(Scrollable).first;
    for (var i = 0; i < 4; i++) {
      await tester.drag(scroll, const Offset(0, -350));
      await wait(1200);
    }
    await tap('mode-after', after: 1500);
    await tester.drag(scroll, const Offset(0, -400));
    await wait(2500);

    // The funeral, within budget.
    ProviderScope.containerOf(
      tester.element(find.byType(MitrApp)),
    ).read(routerProvider).go('/plan/talk');
    await wait(1500);
    await tester.scrollUntilVisible(
      find.byKey(const Key('open-card-funeral')),
      300,
      scrollable: find.descendant(
        of: find.byKey(const Key('chat-list')),
        matching: find.byType(Scrollable),
      ),
    );
    await tap('open-card-funeral', after: 2500);
    for (var i = 0; i < 3; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -350));
      await wait(1300);
    }
    await tap('package-use', after: 1500);
    await tester.scrollUntilVisible(
      find.byKey(const Key('funeral-total')),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await wait(4000);
  });
}
