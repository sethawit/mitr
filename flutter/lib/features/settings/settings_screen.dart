import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../l10n/l10n.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final account = ref.watch(accountProvider)!;

    Future<void> signOut() async {
      final ok = await confirmDialog(
        context,
        title: tr.signOutTitle,
        body: tr.signOutBody,
        confirm: tr.signOut,
      );
      if (ok) ref.read(sessionProvider.notifier).signOut();
    }

    return PageScaffold(
      title: tr.navSettings,
      children: [
        SectionCard(
          title: account.name,
          icon: Icons.person_outline,
          subtitle: account.email,
          child: account.isPatient
              ? const SizedBox.shrink()
              : Text(tr.familyOf(account.patientName ?? '')),
        ),
        SectionCard(
          title: tr.languageLabel,
          icon: Icons.translate,
          child: const Align(
            alignment: Alignment.centerLeft,
            child: LanguageSwitch(),
          ),
        ),
        if (account.isPatient)
          SectionCard(
            title: tr.familiesTitle,
            icon: Icons.family_restroom,
            subtitle: tr.familiesSubtitle,
            child: Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton(
                key: const Key('settings-family'),
                onPressed: () => context.go('/members'),
                child: Text(tr.manageFamily),
              ),
            ),
          ),
        SectionCard(
          title: tr.privacyTitle,
          icon: Icons.shield_outlined,
          subtitle: account.emailVerified
              ? tr.privacySubtitle
              : tr.verifyPending,
          child: Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              key: const Key('settings-privacy'),
              onPressed: () => context.go('/settings/privacy'),
              child: Text(tr.open),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.tonalIcon(
            key: const Key('sign-out'),
            onPressed: signOut,
            icon: const Icon(Icons.logout),
            label: Text(tr.signOut),
          ),
        ),
      ],
    );
  }
}
