import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitr/core/providers.dart';
import 'package:mitr/data/mock/mock_store.dart';
import 'package:mitr/data/models/funeral.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ProviderContainer container;
  late String areaId;

  setUp(() async {
    final data =
        jsonDecode(File('assets/demo/snapshot.json').readAsStringSync())
            as Map<String, dynamic>;
    const alex = 'alex@example.com';
    SharedPreferences.setMockInitialValues({
      'mitr_locale': 'en',
      'mitr_session': jsonEncode({
        'account': data['people'][alex]['account'],
        'token': '${MockStore.tokenPrefix}$alex',
      }),
    });
    container = ProviderContainer(
      overrides: [
        prefsProvider.overrideWithValue(await SharedPreferences.getInstance()),
        mockStoreProvider.overrideWithValue(MockStore(data)),
      ],
    );
    areaId = (await container.read(reposProvider).funeral.listAreas()).first.id;
  });
  tearDown(() => container.dispose());

  for (final religion in ['buddhist', 'christian', 'muslim']) {
    test('a $religion low-cost package and list keep to that faith', () async {
      final funeral = container.read(reposProvider).funeral;
      final prefs = FuneralPreferences(religion: religion, budget: 'low');
      final vendors = await funeral.listVendors(areaId, prefs: prefs);
      final temples = vendors.where((v) => v.kind == VendorKind.temple);
      expect(temples, isNotEmpty);
      expect(temples.every((v) => v.tags.contains(religion)), isTrue);

      final pkg = await funeral.suggestPackage(areaId, prefs);
      final byId = {for (final v in vendors) v.id: v};
      expect(byId[pkg[VendorKind.temple]]!.tags, contains(religion));
      expect(pkg.keys.toSet(), VendorKind.values.toSet());
    });
  }

  test('a Muslim package serves halal food', () async {
    final funeral = container.read(reposProvider).funeral;
    const prefs = FuneralPreferences(religion: 'muslim', budget: 'low');
    final vendors = await funeral.listVendors(areaId, prefs: prefs);
    final pkg = await funeral.suggestPackage(areaId, prefs);
    final food = vendors.firstWhere((v) => v.id == pkg[VendorKind.food]);
    expect(food.tags, contains('halal'));
  });
}
