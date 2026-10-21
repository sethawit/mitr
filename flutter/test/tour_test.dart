// Renders every screen on the demo data at a small phone's width, in Thai
// and English, and fails on any overflow or build error. Screenshots land
// in build/tour/ for a look: `flutter test test/tour_test.dart`.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitr/app.dart';
import 'package:mitr/core/config/app_config.dart';
import 'package:mitr/core/providers.dart';
import 'package:mitr/core/routing/app_router.dart';
import 'package:mitr/data/mock/mock_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _snapshot = File('assets/demo/snapshot.json').readAsStringSync();

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(
      Future.value(ByteData.sublistView(File(f).readAsBytesSync())),
    );
  }
  await loader.load();
}

String _flutterRoot() =>
    Platform.environment['FLUTTER_ROOT'] ??
    File(
      Platform.resolvedExecutable,
    ).parent.parent.parent.parent.parent.parent.path;

/// One screen to visit: who is looking, from which view, at which route.
typedef Stop = ({
  String? who,
  String view,
  String route,
  String name,
  bool circle,
});

void main() {
  final data = jsonDecode(_snapshot) as Map<String, dynamic>;
  final people = data['people'] as Map<String, dynamic>;
  String personId(String email) =>
      (people[email]['account'] as Map)['personId'] as String;

  final therapist =
      (((data['responses']['_']['en'] as Map).entries.firstWhere(
                (e) =>
                    e.key.startsWith('GET /api/v1/therapists?') &&
                    (e.value['body'] as List).isNotEmpty,
              )).value['body']
              as List)
          .first['id'];

  const alex = 'alex@example.com';
  const mali = 'mali@example.com';
  final stops = <Stop>[
    for (final r in [
      '/welcome',
      '/explore',
      '/signup',
      '/signin',
      '/forgot',
      '/join',
    ])
      (who: null, view: 'individual', route: r, name: 'out$r', circle: false),
    for (final r in [
      '/home',
      '/guide',
      '/plan',
      '/plan/talk',
      '/plan/living-will',
      '/plan/rights',
      '/plan/wishes',
      '/funeral',
      '/funeral/pay',
      '/care',
      '/care/members',
      '/care/vault',
      '/care/tasks',
      '/care/therapy',
      '/care/therapy/t/$therapist',
      '/settings',
      '/settings/privacy',
      '/notifications',
    ])
      (who: alex, view: 'individual', route: r, name: 'alex$r', circle: false),
    for (final r in ['/family', '/members', '/notifications'])
      (
        who: alex,
        view: 'family',
        route: r,
        name: 'alex-family$r',
        circle: false,
      ),
    for (final r in [
      '/home',
      '/plan',
      '/funeral',
      '/care',
      '/care/therapy',
      '/care/vault',
    ])
      (who: mali, view: 'individual', route: r, name: 'mali$r', circle: false),
    for (final r in [
      '/family',
      '/care/wishes',
      '/care/for-you',
      '/care/tasks',
      '/care/vault',
    ])
      (
        who: 'fah@example.com',
        view: 'family',
        route: r,
        name: 'fah$r',
        circle: false,
      ),
    for (final r in ['/family', '/care/vault'])
      (
        who: 'namsai@example.com',
        view: 'family',
        route: r,
        name: 'namsai$r',
        circle: false,
      ),
    // CIRCLE_NAV
    for (final r in [
      '/welcome',
      for (final s in Situation.values) '/start/${s.name}',
    ])
      (
        who: null,
        view: 'individual',
        route: r,
        name: 'circle-out$r',
        circle: true,
      ),
    for (final r in ['/home', '/space', '/start/bereaved'])
      (
        who: alex,
        view: 'individual',
        route: r,
        name: 'circle-alex$r',
        circle: true,
      ),
    for (final r in ['/family'])
      (
        who: 'fah@example.com',
        view: 'family',
        route: r,
        name: 'circle-fah$r',
        circle: true,
      ),
  ];

  setUpAll(() async {
    await _loadFont('Anuphan', ['assets/fonts/Anuphan-Variable.ttf']);
    await _loadFont('PlexMono', [
      'assets/fonts/IBMPlexMono-Regular.ttf',
      'assets/fonts/IBMPlexMono-Medium.ttf',
    ]);
    await _loadFont('MaterialIcons', [
      '${_flutterRoot()}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
  });

  for (final lang in ['th', 'en']) {
    for (final stop in stops) {
      testWidgets(
        '$lang ${stop.name}',
        timeout: const Timeout(Duration(seconds: 60)),
        (tester) async {
          tester.view.physicalSize = const Size(1125, 2436);
          tester.view.devicePixelRatio = 3;
          addTearDown(tester.view.reset);

          final problems = <String>[];
          final previous = FlutterError.onError;
          FlutterError.onError = (d) =>
              problems.add(d.exceptionAsString().split('\n').take(3).join(' '));

          final who = stop.who;
          SharedPreferences.setMockInitialValues({
            'mitr_locale': lang,
            'mitr_view': stop.view,
            'mitr_guide_seen': stop.route != '/guide',
            if (stop.circle) 'mitr_situation': 'bereaved',
            if (who != null) ...{
              'mitr_session': jsonEncode({
                'account': people[who]['account'],
                'token': '${MockStore.tokenPrefix}$who',
              }),
              // Family view: the first person who shares with them.
              if (stop.view == 'family' &&
                  (people[who]['account']['caringFor'] as List).isNotEmpty)
                'mitr_selected_person':
                    people[who]['account']['caringFor'][0]['personId'],
              if (stop.view == 'family' &&
                  (people[who]['account']['caringFor'] as List).isEmpty)
                'mitr_selected_person': personId(who),
            },
          });
          final prefs = await SharedPreferences.getInstance();
          final store = MockStore(
            jsonDecode(_snapshot) as Map<String, dynamic>,
          );
          final boundary = GlobalKey();
          final container = ProviderContainer(
            // As in main(): a failed load shows its error instead of retrying.
            retry: (_, _) => null,
            overrides: [
              prefsProvider.overrideWithValue(prefs),
              mockStoreProvider.overrideWithValue(store),
              if (stop.circle)
                configProvider.overrideWithValue(
                  const AppConfig(
                    apiBaseUrl: AppConfig.defaultApiBaseUrl,
                    environment: AppEnvironment.demo,
                    circleNav: true,
                  ),
                ),
            ],
          );
          addTearDown(container.dispose);
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: RepaintBoundary(key: boundary, child: const MitrApp()),
            ),
          );
          await tester.pump(const Duration(milliseconds: 100));
          container.read(routerProvider).go(stop.route);
          for (var i = 0; i < 12; i++) {
            await tester.pump(const Duration(milliseconds: 250));
          }

          final out = File(
            'build/tour/$lang/${stop.name.replaceAll('/', '_')}.png',
          )..parent.createSync(recursive: true);
          await tester.runAsync(() async {
            final ro =
                boundary.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final image = await ro.toImage(pixelRatio: 1);
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            out.writeAsBytesSync(png!.buffer.asUint8List());
          });
          // Every word the screen builds, scrolled into view or not.
          final texts = tester
              .widgetList<RichText>(find.byType(RichText))
              .map((w) => w.text.toPlainText())
              .toList();
          File('build/tour/text/$lang/${stop.name.replaceAll('/', '_')}.txt')
            ..parent.createSync(recursive: true)
            ..writeAsStringSync(texts.join('\n'));
          final words = texts
              .join(' ')
              .split(RegExp(r'\s+'))
              .where((w) => w.isNotEmpty)
              .length;
          File('build/tour/words.tsv').writeAsStringSync(
            '$lang\t${stop.name}\t$words\n',
            mode: FileMode.append,
          );
          // The screen the router actually shows (a redirect is a finding too).
          final at = container.read(routerProvider).state.matchedLocation;
          FlutterError.onError = previous;
          if (problems.isNotEmpty) {
            File('build/tour/problems.txt').writeAsStringSync(
              '$lang ${stop.name} (shown: $at)\n  ${problems.toSet().join('\n  ')}\n',
              mode: FileMode.append,
            );
          }
          expect(problems, isEmpty, reason: '${stop.route} (shown: $at)');
          // A word budget keeps screens scannable. Thai has no spaces
          // between words, so only English is counted.
          if (lang == 'en') {
            expect(
              words,
              lessThanOrEqualTo(180),
              reason: '${stop.route} words',
            );
          }
        },
      );
    }
  }
}
