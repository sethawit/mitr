import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitr/core/providers.dart';
import 'package:mitr/core/widgets/common.dart';
import 'package:mitr/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pump(WidgetTester t, SharedPreferences prefs) => t.pumpWidget(
  ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: const MaterialApp(
      locale: Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: NoteOnce('x', 'Not medical advice.')),
    ),
  ),
);

void main() {
  testWidgets('a closed note stays an info button, and opens again', (t) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await _pump(t, prefs);
    expect(find.text('Not medical advice.'), findsOneWidget);

    await t.tap(find.byIcon(Icons.close));
    await t.pump();
    expect(find.text('Not medical advice.'), findsNothing);

    // A new visit remembers it was read.
    await t.pumpWidget(const SizedBox());
    await _pump(t, prefs);
    expect(find.text('Not medical advice.'), findsNothing);

    await t.tap(find.byKey(const Key('note-x')));
    await t.pump();
    expect(find.text('Not medical advice.'), findsOneWidget);
  });
}
