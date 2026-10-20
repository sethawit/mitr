import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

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
        Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.accentSoft,
              child: Text(
                account.name.characters.firstOrNull ?? '?',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: AppColors.accent),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    account.isPatient
                        ? account.email
                        : tr.familyOf(account.patientName ?? ''),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        TileGroup(
          children: [
            ListTile(
              leading: const IconTile(Icons.translate),
              title: Text(tr.languageLabel),
              trailing: const LanguageSwitch(),
            ),
            const ViewSwitch(),
            if (account.isPatient)
              ListTile(
                key: const Key('settings-family'),
                leading: const IconTile(Icons.family_restroom),
                title: Text(tr.manageFamily),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go('/members'),
              ),
            ListTile(
              key: const Key('settings-privacy'),
              leading: const IconTile(Icons.shield_outlined),
              title: Text(tr.privacyTitle),
              subtitle: account.emailVerified ? null : Text(tr.verifyPending),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/settings/privacy'),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('sign-out'),
            onPressed: signOut,
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            icon: const Icon(Icons.logout),
            label: Text(tr.signOut),
          ),
        ),
      ],
    );
  }
}
