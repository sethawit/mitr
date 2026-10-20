import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:mitr/core/providers.dart';
import 'package:mitr/core/queries.dart';
import 'package:mitr/core/session/session.dart';
import 'package:mitr/data/models/insurance.dart';
import 'package:mitr/features/insurance/analysis_screen.dart';
import 'package:mitr/features/insurance/claims_screen.dart';
import 'package:mitr/features/insurance/insurance_screens.dart';
import 'package:mitr/features/insurance/market_screen.dart';
import 'package:mitr/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _policy = Policy(
  id: 'pol_1',
  kind: 'life',
  insurerId: 'ins_demo_life',
  insurerName: 'Demo Life Assurance',
  product: 'Family Term 20',
  coverage: 2000000,
  premium: 1500,
  frequency: 'monthly',
  renewsOn: DateTime.now().add(const Duration(days: 40)),
  beneficiaries: const [
    Beneficiary(name: 'Fah', relationship: 'daughter', share: 60),
    Beneficiary(name: 'Ton', relationship: 'son', share: 40),
  ],
);

late SharedPreferences _prefs;

Widget _app(Widget child, {String? subject}) => ProviderScope(
  overrides: [
    prefsProvider.overrideWithValue(_prefs),
    accountProvider.overrideWith((ref) => null),
    subjectProvider.overrideWith((ref) => subject),
    policiesProvider.overrideWith((ref) async => [_policy]),
    claimsProvider.overrideWith(
      (ref) async => [
        ClaimCase.fromJson({
          'id': 'clm_1',
          'policyId': 'pol_1',
          'policyName': 'Family Term 20',
          'kind': 'death',
          'status': 'more_documents',
          'insurerName': 'Demo Life Assurance',
          'claimContact': {'phone': '02-000-1111', 'email': ''},
          'claimantName': 'Fah',
          'tasks': [
            {
              'id': 't1',
              'title': 'Copy of the death certificate',
              'status': 'done',
              'category': 'claim',
            },
            {
              'id': 't2',
              'title': 'Fill in the death claim form',
              'status': 'todo',
              'category': 'claim',
            },
          ],
        }),
      ],
    ),
    productsProvider.overrideWith(
      (ref) async => [
        Product.fromJson({
          'id': 'prd_term20',
          'category': 'life',
          'name': 'Family Term 20 (demo)',
          'summary': 'A lump sum',
          'benefits': ['Cover'],
          'conditions': ['Aged 20-60'],
          'exclusions': ['Suicide in year one'],
          'premiumRange': {'min': 6000, 'max': 32000},
        }),
      ],
    ),
    inquiriesProvider.overrideWith(
      (ref) async => [
        Inquiry.fromJson({
          'id': 'inq_1',
          'status': 'awaiting_consent',
          'forSelf': false,
          'requesterName': 'Fah',
          'subjectName': 'Mali',
          'insurerName': 'Demo Life Assurance',
          'awaitingMyConsent': true,
        }),
      ],
    ),
    myMembersProvider.overrideWith((ref) async => []),
    analysisProvider.overrideWith(
      (ref) async => ProtectionAnalysis.fromJson({
        'goals': [
          {'kind': 'debts', 'amount': 1500000},
        ],
        'inventory': {
          'life': {'count': 1, 'cover': 1000000},
        },
        'renewals': [],
        'questions': [
          {
            'kind': 'life_gap',
            'text': 'Ask a licensed professional about the difference.',
          },
        ],
      }),
    ),
    insurersProvider.overrideWith(
      (ref) async => const [
        Insurer(
          id: 'ins_demo_life',
          name: 'Demo Life Assurance',
          claimPhone: '02-000-1111',
        ),
      ],
    ),
  ],
  child: MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  ),
);

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    _prefs = await SharedPreferences.getInstance();
  });

  setUp(() => Intl.defaultLocale = 'en');

  testWidgets('My Protection totals cover and a year of premiums', (t) async {
    await t.pumpWidget(_app(const ProtectionScreen()));
    await t.pumpAndSettle();
    expect(find.text('Family Term 20'), findsOneWidget);
    expect(find.text('฿2,000,000'), findsNWidgets(2));
    expect(find.text('฿18,000'), findsOneWidget, reason: '1,500 a month');
    expect(find.byKey(const Key('policy-add')), findsOneWidget);
  });

  testWidgets('someone else\'s policies are read-only', (t) async {
    await t.pumpWidget(_app(const ProtectionScreen(), subject: 'pat_mali'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('policy-add')), findsNothing);

    await t.pumpWidget(
      _app(const PolicyScreen(policyId: 'pol_1'), subject: 'pat_mali'),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const Key('policy-save')), findsNothing);
  });

  testWidgets('the form loads beneficiaries and blocks shares over 100%', (
    t,
  ) async {
    await t.pumpWidget(_app(const PolicyScreen(policyId: 'pol_1')));
    await t.pumpAndSettle();
    expect(find.text('Claims: 02-000-1111 · '), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Fah'), findsOneWidget);
    await t.enterText(find.byKey(const Key('ben-share-1')), '50');
    await t.pump();
    expect(find.text('Shares add up to more than 100%'), findsOneWidget);
    final save = t.widget<FilledButton>(find.byKey(const Key('policy-save')));
    expect(save.onPressed, isNull);
  });

  testWidgets('a claim shows its documents, status and insurer', (t) async {
    await t.pumpWidget(_app(const ClaimsScreen()));
    await t.pumpAndSettle();
    expect(find.text('Started by Fah · documents 1/2'), findsOneWidget);
    expect(find.text('More documents asked'), findsWidgets);
    expect(find.textContaining('02-000-1111'), findsOneWidget);
    expect(find.byKey(const Key('claim-help-clm_1')), findsOneWidget);
  });

  testWidgets('asking for myself needs my consent first', (t) async {
    await t.pumpWidget(_app(const MarketScreen()));
    await t.pumpAndSettle();
    expect(find.text('1 waiting for your consent'), findsOneWidget);
    await t.tap(find.byKey(const Key('product-prd_term20')));
    await t.pumpAndSettle();
    expect(find.textContaining('not a quote'), findsOneWidget);
    await t.scrollUntilVisible(
      find.byKey(const Key('ask-send')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    FilledButton send() =>
        t.widget<FilledButton>(find.byKey(const Key('ask-send')));
    expect(send().onPressed, isNull);
    await t.tap(find.byKey(const Key('ask-consent')));
    await t.pump();
    expect(send().onPressed, isNotNull);
  });

  testWidgets('a loved one sees the request waiting for their consent', (
    t,
  ) async {
    await t.pumpWidget(_app(const InquiriesScreen()));
    await t.pumpAndSettle();
    expect(find.text('Fah asked for Mali'), findsOneWidget);
    expect(find.byKey(const Key('inq-agree-inq_1')), findsOneWidget);
  });

  testWidgets(
    'the review keeps the person\'s amounts and asks, never advises',
    (t) async {
      await t.pumpWidget(_app(const AnalysisScreen()));
      await t.pumpAndSettle();
      expect(find.widgetWithText(TextField, '1500000'), findsOneWidget);
      expect(
        find.text('•  Ask a licensed professional about the difference.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('referral')), findsOneWidget);
    },
  );
}
