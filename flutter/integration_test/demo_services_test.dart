import 'dart:async';
// Three short service demos for screen recording, one per test, each under
// 15 seconds from the first keystroke:
//   flutter test integration_test/demo_services_test.dart -d <sim> \
//     --plain-name "living will"   (or "therapist", "funeral")
// Each test prints DEMO_START / DEMO_END with epoch seconds so the recording
// can be trimmed exactly. DEMO_LANG=th plays the Thai lines.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mitr/app.dart';
import 'package:mitr/core/providers.dart';
import 'package:mitr/core/routing/app_router.dart';
import 'package:mitr/core/voice/voice_service.dart';
import 'package:mitr/data/mock/mock_repository.dart';
import 'package:mitr/data/mock/seed.dart';
import 'package:mitr/data/mock/seed_en.dart';
import 'package:mitr/data/models/account.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _lang = String.fromEnvironment('DEMO_LANG', defaultValue: 'en');

/// Voice mode: Mali speaks into the mic and Mitr reads replies aloud. The
/// audio is added afterwards from the DEMO_SAY marks this prints.
const _voice = bool.fromEnvironment('DEMO_VOICE');

/// Seconds each spoken line lasts: p0,p1,p2 (Mali) then the Mitr replies
/// m0,m1,m2 and the Living Will follow-ups m0b,m0c.
Map<String, double> get _dur {
  const raw = String.fromEnvironment('DEMO_DUR');
  return {
    for (final kv in raw.split(',').where((x) => x.contains('=')))
      kv.split('=')[0]: double.parse(kv.split('=')[1]),
  };
}

double _secs(String key, double fallback) => _dur[key] ?? fallback;

double _epoch() => DateTime.now().millisecondsSinceEpoch / 1000;

/// Dictation without a microphone: the words of the current line appear as
/// they are "spoken", then the chat sends them.
class _ScriptedVoice implements VoiceService {
  String line = '';
  double seconds = 3;

  @override
  Future<bool> init() async => true;

  @override
  Future<void> listen(
    String lang,
    void Function(String words, bool done) onWords,
  ) async {
    final words = line.split(' ');
    final step = Duration(
      milliseconds: (seconds * 1000 / words.length).round(),
    );
    for (var i = 1; i < words.length; i++) {
      await Future<void>.delayed(step);
      onWords(words.take(i).join(' '), false);
    }
    await Future<void>.delayed(step);
    onWords(line, false);
    // A breath after the last word before it is sent, so Mitr's reply
    // never runs straight on from Mali.
    await Future<void>.delayed(const Duration(milliseconds: 450));
    onWords(line, true);
  }

  @override
  Future<void> stopListening() async {}

  @override
  Future<void> speak(String text, String lang) async =>
      debugPrint('DEMO_SAY ${_epoch()} mitr|$text');

  @override
  Future<void> stopSpeaking() async {}
}

final _scripted = _ScriptedVoice();

const _lines = {
  'en': [
    'Mitr, how can I avoid prolonged suffering and preserve my dignity?',
    "Can I arrange emotional support for my daughter after I'm gone?",
    "Thank you, Mitr. That's a relief. Can you also help plan my funeral "
        'within my budget, with flowers I love?',
  ],
  'th': [
    'มิตร ฉันจะไม่ต้องทรมานนาน และรักษาศักดิ์ศรีได้อย่างไร',
    'ฉันจองคนดูแลใจให้ลูกสาวไว้หลังฉันจากไปได้ไหม',
    'ขอบคุณนะมิตร ช่วยวางแผนงานศพในงบที่มี กับดอกไม้ที่ฉันชอบได้ไหม',
  ],
};

class _Demo {
  _Demo(this.tester);
  final WidgetTester tester;

  Future<void> wait(int ms) async {
    final end = DateTime.now().add(Duration(milliseconds: ms));
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  /// Screens load through the mock's latency; wait for [f] to appear.
  Future<void> waitFor(Finder f, String key) async {
    final until = DateTime.now().add(const Duration(seconds: 6));
    while (f.evaluate().isEmpty && DateTime.now().isBefore(until)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    if (f.evaluate().isEmpty) {
      final route = ProviderScope.containerOf(
        tester.element(find.byType(MitrApp)),
      ).read(routerProvider).state.uri;
      throw StateError('No $key on $route');
    }
  }

  Future<void> tap(String key, {int after = 700}) async {
    final f = find.byKey(Key(key));
    await waitFor(f, key);
    await tester.ensureVisible(f);
    await wait(120);
    await tester.tap(f);
    await wait(after);
  }

  Future<void> type(String key, String text, {int msPerChar = 22}) async {
    await waitFor(find.byKey(Key(key)), key);
    final f = find.descendant(
      of: find.byKey(Key(key)),
      matching: find.byType(EditableText),
    );
    final target = f.evaluate().isEmpty ? find.byKey(Key(key)) : f;
    await tester.tap(target);
    for (var i = 1; i <= text.length; i++) {
      await tester.enterText(target, text.substring(0, i));
      await tester.pump(Duration(milliseconds: msPerChar));
    }
    await wait(120);
  }

  Future<void> scrollTo(String key, {double by = -250, String? within}) async {
    await tester.scrollUntilVisible(
      find.byKey(Key(key)),
      by,
      scrollable: within == null
          ? find.byType(Scrollable).first
          : find.descendant(
              of: find.byKey(Key(within)),
              matching: find.byType(Scrollable),
            ),
      duration: const Duration(milliseconds: 250),
    );
    await wait(250);
  }

  /// Mali signed in, sitting in the chat with Mitr's greeting.
  Future<void> openChat({Future<bool> Function(Uri)? opener}) async {
    await loadSeedOverlay(rootBundle);
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await prefs.setString('mitr_locale', _lang);
    if (_voice) await prefs.setBool('mitr_chat_speak', true);
    final store = await MockStore.load(prefs);
    final mali = store.state.accounts
        .firstWhere((a) => a.account.id == DemoIds.maliAccount)
        .account;
    await prefs.setString(
      'mitr_session',
      jsonEncode(AuthSession(account: mali, token: 'demo').toJson()),
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          mockStoreProvider.overrideWithValue(store),
          mockLatencyProvider.overrideWithValue(
            const Duration(milliseconds: 120),
          ),
          if (opener != null) linkOpenerProvider.overrideWithValue(opener),
          if (_voice) voiceServiceProvider.overrideWithValue(_scripted),
        ],
        child: const MitrApp(),
      ),
    );
    await wait(800);
    ProviderScope.containerOf(
      tester.element(find.byType(MitrApp)),
    ).read(routerProvider).go('/plan/talk');
    // Mitr speaks first; Mali waits for it to finish.
    await wait(1500);
  }

  double? _start;
  void start() {
    if (_start != null) return;
    _start = DateTime.now().millisecondsSinceEpoch / 1000;
    debugPrint('DEMO_START $_start');
  }

  void end() {
    final now = DateTime.now().millisecondsSinceEpoch / 1000;
    debugPrint('DEMO_END $now (${(now - _start!).toStringAsFixed(1)} s)');
  }

  /// Mali asks; Mitr's reply appears and, with voice, is read out. With
  /// [lead], Mali starts using the feature in the last [lead] seconds of it.
  Future<void> ask(int i, {double lead = 0}) async {
    final line = _lines[_lang]![i];
    if (!_voice) {
      await type('chat-input', line);
      await tap('chat-send', after: 2300);
      return;
    }
    _scripted
      ..line = line
      ..seconds = _secs('p$i', 3.5);
    await tap('chat-mic', after: 0);
    debugPrint('DEMO_SAY ${_epoch()} p$i');
    await wait((_secs('p$i', 3.5) * 1000).round() + 450 + 220);
    await wait(((_secs('m$i', 5) - lead + 0.15) * 1000).round());
  }

  /// Waits for a short spoken follow-up to finish, then a beat.
  Future<void> listenTo(String key, double fallback) async {
    if (_voice) await wait(((_secs(key, fallback) + 0.3) * 1000).round());
  }

  /// The app goes out (to the e-Living Will site) and comes back. Only
  /// inactive → resumed: a paused app stops drawing frames on a device.
  Future<void> leaveAndReturn() async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await wait(250);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Each clip: Mali taps the mic and asks, Mitr answers aloud, then she
  // uses the feature at an easy pace. Under 15 seconds each.
  testWidgets('living will', (tester) async {
    final d = _Demo(tester);
    // The official site opens in the browser; the recording stays in the
    // app, so the visit is simulated.
    await d.openChat(opener: (_) async => true);
    d.start();
    await d.ask(0, lead: 2.0);
    await d.scrollTo(
      'open-card-open_e_living_will',
      by: 250,
      within: 'chat-list',
    );
    await d.wait(700);
    await d.tap('open-card-open_e_living_will', after: 300);
    await d.leaveAndReturn();
    await d.wait(1600);
    await d.tap('chip-yes', after: 1800);
    d.end();
  });

  testWidgets('therapist', (tester) async {
    final d = _Demo(tester);
    await d.openChat();
    d.start();
    await d.ask(1, lead: 2.5);
    await d.tap('open-card-therapist', after: 650);
    await d.type(
      'therapy-name',
      _lang == 'th' ? 'น้องฟ้า' : 'Fah',
      msPerChar: 60,
    );
    await d.type('therapy-age', '9', msPerChar: 60);
    await d.tap('therapy-search', after: 550);
    await d.tap('therapist-th-01', after: 900);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await d.wait(500);
    await d.tap('therapy-continue', after: 450);
    await d.tap('pay-start', after: 550);
    await d.tap('pay-simulate', after: 950);
    d.end();
  });

  testWidgets('funeral', (tester) async {
    final d = _Demo(tester);
    await d.openChat();
    d.start();
    await d.ask(2);
    await d.tap('open-card-funeral', after: 800);
    await d.scrollTo('budget-package', by: 300);
    // Bring the whole package card into view, not just its button. The
    // scroll animates while the wait below pumps frames.
    unawaited(
      Scrollable.ensureVisible(
        tester.element(find.byKey(const Key('budget-package'))),
        alignment: 0.05,
        duration: const Duration(milliseconds: 300),
      ),
    );
    await d.wait(1100);
    await d.tap('package-use', after: 600);
    await d.scrollTo('funeral-total', by: 500);
    await d.wait(700);
    await d.tap('funeral-pay', after: 600);
    await d.tap('pay-start', after: 900);
    await d.tap('pay-simulate', after: 1100);
    d.end();
  });
}
