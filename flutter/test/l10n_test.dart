import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:mitr/core/format.dart';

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
    });
  });
}
