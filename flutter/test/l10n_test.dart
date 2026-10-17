import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:mitr/core/format.dart';
import 'package:mitr/data/mock/mock_repository.dart';
import 'package:mitr/data/mock/seed.dart';
import 'package:mitr/data/mock/seed_en.dart';
import 'package:mitr/data/models/people.dart';

// Thai letters, vowels and marks; excludes the baht sign (U+0E3F), which
// English amounts use too.
final _thai = RegExp('[\\u0E01-\\u0E3A\\u0E40-\\u0E5B]');

Map<String, dynamic> _arb(String lang) =>
    jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _placeholders(String v) =>
    RegExp(r'\{(\w+)\}').allMatches(v).map((m) => m.group(1)!).toSet();

void main() {
  group('ARB files', () {
    test('th and en have the same keys and placeholders', () {
      final th = _arb('th'), en = _arb('en');
      Set<String> keys(Map<String, dynamic> m) =>
          m.keys.where((k) => !k.startsWith('@')).toSet();
      expect(keys(en), keys(th));
      for (final k in keys(th)) {
        expect(
          _placeholders(en[k] as String),
          _placeholders(th[k] as String),
          reason: k,
        );
      }
    });

    test('placeholder metadata follows the order used in the Thai text', () {
      // gen-l10n orders method parameters by this metadata; callers pass
      // arguments in reading order.
      final th = _arb('th');
      for (final e in th.entries.where(
        (e) => e.key.startsWith('@') && e.key != '@@locale',
      )) {
        final declared = ((e.value as Map)['placeholders'] as Map? ?? const {})
            .keys
            .toList();
        final used = RegExp(r'\{(\w+)\}')
            .allMatches(th[e.key.substring(1)] as String)
            .map((m) => m.group(1))
            .toSet()
            .toList();
        expect(declared, used, reason: e.key);
      }
    });

    test('English strings contain no Thai script', () {
      final en = _arb('en');
      for (final e in en.entries.where((e) => !e.key.startsWith('@'))) {
        expect(_thai.hasMatch(e.value as String), isFalse, reason: e.key);
      }
    });

    test('no hard-coded Thai UI strings remain in features or core', () {
      final offenders = <String>[];
      for (final dir in ['lib/features', 'lib/core']) {
        for (final f in Directory(
          dir,
        ).listSync(recursive: true).whereType<File>()) {
          // Thai month abbreviations are formatting data, not UI copy.
          if (!f.path.endsWith('.dart') ||
              f.path.endsWith('core/format.dart')) {
            continue;
          }
          final lines = f.readAsLinesSync();
          for (var i = 0; i < lines.length; i++) {
            final l = lines[i].trim();
            if (l.startsWith('//')) continue;
            if (_thai.hasMatch(l)) offenders.add('${f.path}:${i + 1}');
          }
        }
      }
      expect(offenders, isEmpty);
    });
  });

  group('date formatting follows the app language', () {
    final d = DateTime.utc(2026, 10, 17, 2, 30); // 09:30 in Bangkok
    tearDown(() => Intl.defaultLocale = 'th');

    test('Thai uses Buddhist year', () {
      Intl.defaultLocale = 'th';
      expect(fmtDate(d), '17 ต.ค. 2569');
      expect(fmtDateTime(d), '17 ต.ค. 2569 09:30 น.');
      expect(fmtBaht(150000), '150,000 บาท');
    });

    test('English uses Gregorian year', () {
      Intl.defaultLocale = 'en';
      expect(fmtDate(d), '17 Oct 2026');
      expect(fmtDateTime(d), '17 Oct 2026, 09:30');
      expect(fmtBaht(150000), '฿150,000');
      expect(
        relativeDays(d, now: d.add(const Duration(days: 2))),
        '2 days ago',
      );
    });
  });

  group('mock repository in English', () {
    setUpAll(() => setSeedOverlay(File(seedOverlayAsset).readAsStringSync()));

    late MockStore store;
    late MockRepository en;
    final patient = demoUserFor(UserRole.patient);
    const pid = DemoIds.patient;

    setUp(() {
      store = MockStore.memory();
      en = MockRepository(store, latency: Duration.zero, languageCode: 'en');
    });

    test('seed records are overlaid, stored data is untouched', () async {
      final docs = await en.listDocuments(pid, patient);
      final seeded = docs.firstWhere((d) => d.title.startsWith('Copy of'));
      expect(seeded.title, 'Copy of life insurance policy (DEMO)');
      expect(
        store.state.documents.map((d) => d.title),
        contains('สำเนากรมธรรม์ประกันชีวิต (DEMO)'),
      );
      final p = await en.getPatient(pid);
      expect(p.displayName, contains('สมศรี'), reason: 'names stay Thai');
    });

    test('user-entered text is shown as typed', () async {
      await en.addContact(pid, 'คุณใหม่ (DEMO)', 'เพื่อนบ้าน', null);
      final grants = await en.getAccess(pid);
      expect(grants.map((g) => g.relation), contains('เพื่อนบ้าน'));
      expect(grants.map((g) => g.relation), contains('Son'));
    });

    test('preparation questions and plan come back in English', () async {
      final first = await en.resume(pid);
      expect(first.question!.text, startsWith('If one day'));
      expect(_thai.hasMatch(first.question!.options.first.label), isFalse);
    });

    test('guide answers come back in English for either language', () async {
      final a1 = await en.askQuestion('What is a living will?');
      final a2 = await en.askQuestion('พินัยกรรมคืออะไร');
      expect(a1.sourceArticleId, 'cg-living-will');
      expect(a2.sourceArticleId, 'cg-living-will');
      expect(_thai.hasMatch(a1.text), isFalse);
      expect(
        (await en.listGuides()).every((g) => !_thai.hasMatch(g.title)),
        isTrue,
      );
    });

    test('templates are English', () async {
      final wish = await en.generateSummary({'matters_most': 'family dinners'});
      expect(wish.text, contains('What matters most: family dinners'));
      expect(_thai.hasMatch(wish.text), isFalse);
    });
  });
}
