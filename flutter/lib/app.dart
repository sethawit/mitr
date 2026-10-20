import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers.dart';
import 'core/routing/app_router.dart';
import 'core/session/session.dart';
import 'l10n/l10n.dart';
import 'theme/app_theme.dart';

class MitrApp extends ConsumerStatefulWidget {
  const MitrApp({super.key});

  @override
  ConsumerState<MitrApp> createState() => _MitrAppState();
}

class _MitrAppState extends ConsumerState<MitrApp> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_refreshAccount);
  }

  Future<void> _refreshAccount() async {
    if (ref.read(sessionProvider) == null) return;
    try {
      final account = await ref.read(reposProvider).auth.me();
      if (mounted) ref.read(sessionProvider.notifier).refresh(account);
    } catch (_) {
      // Offline or signed out elsewhere: keep what is stored.
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
