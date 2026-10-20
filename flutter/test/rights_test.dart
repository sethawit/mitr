import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitr/core/providers.dart';
import 'package:mitr/data/mock/mock_store.dart';
import 'package:mitr/features/rights/rights_screen.dart';
import 'package:mitr/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final store = MockStore(
    jsonDecode(File('assets/demo/snapshot.json').readAsStringSync())
        as Map<String, dynamic>,
  );
  String firstSource(String q) {
    final (_, body) = store.handle(
      'POST',
      '${MockStore.prefix}/assistant/ask',
      who: 'alex@example.com',
      body: {'question': q},
    );
    return ((body as Map)['sources'] as List).first['id'] as String;
  }

  test('Thai rights questions open the matching article offline', () {
    expect(firstSource('บัตรทองใช้ที่โรงพยาบาลไหนได้บ้าง'), 'health-uc');
    expect(firstSource('แม่อายุ 65 ได้เบี้ยยังชีพเท่าไหร่'), 'elder-allowance');
    expect(firstSource('บัตรผู้สูงอายุได้สิทธิอะไรบ้าง'), 'elder-rights');
  });

  testWidgets('the allowance table shows once its section opens', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RightsScreen(),
        ),
      ),
    );
    expect(find.text('1,000 baht/month'), findsNothing);
    await tester.tap(find.byKey(const Key('rights-allowance')));
    await tester.pumpAndSettle();
    expect(find.text('600 baht/month'), findsOneWidget);
    expect(find.text('1,000 baht/month'), findsOneWidget);
  });
}
