import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitr/core/providers.dart';
import 'package:mitr/core/session/session.dart';
import 'package:mitr/data/mock/mock_store.dart';
import 'package:mitr/data/models/account.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final data =
      jsonDecode(File('assets/demo/snapshot.json').readAsStringSync())
          as Map<String, dynamic>;
  const alex = 'alex@example.com';
  final account = data['people'][alex]['account'] as Map<String, dynamic>;
  const token = '${MockStore.tokenPrefix}$alex';

  Future<(ProviderContainer, SharedPreferences, TokenStore)> boot(
    Map<String, Object> saved, {
    TokenStore? tokens,
  }) async {
    SharedPreferences.setMockInitialValues(saved);
    final prefs = await SharedPreferences.getInstance();
    final store = tokens ?? TokenStore();
    final c = ProviderContainer(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        tokenStoreProvider.overrideWithValue(store),
        mockStoreProvider.overrideWithValue(MockStore(data)),
      ],
    );
    addTearDown(c.dispose);
    return (c, prefs, store);
  }

  test('a token saved by an older version moves out of preferences', () async {
    final (c, prefs, tokens) = await boot({
      'mitr_session': jsonEncode({'account': account, 'token': token}),
    });
    expect(c.read(sessionProvider)?.token, token);
    expect(tokens.token, token);
    expect(prefs.getString('mitr_session'), isNot(contains(token)));
  });

  test('signing in never writes the token to preferences', () async {
    final (c, prefs, tokens) = await boot({});
    c
        .read(sessionProvider.notifier)
        .signIn(AuthSession(account: Account.fromJson(account), token: token));
    expect(prefs.getString('mitr_session'), isNot(contains(token)));
    expect(tokens.token, token);

    c.read(sessionProvider.notifier).signOut();
    expect(tokens.token, isNull);
    expect(prefs.getString('mitr_session'), isNull);
  });

  test(
    'a restart reads the account from preferences and the token from the store',
    () async {
      final (c, _, _) = await boot({
        'mitr_session': jsonEncode({'account': account}),
      }, tokens: TokenStore(token));
      expect(c.read(sessionProvider)?.account.email, alex);
    },
  );

  test('no token in the store means signed out', () async {
    final (c, _, _) = await boot({
      'mitr_session': jsonEncode({'account': account}),
    });
    expect(c.read(sessionProvider), isNull);
  });
}
