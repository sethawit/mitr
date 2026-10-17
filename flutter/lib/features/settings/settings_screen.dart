import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/providers.dart';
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
    final mock = ref.watch(apiModeProvider) == ApiMode.mock;

    Future<void> signOut() async {
      final ok = await confirmDialog(
        context,
        title: tr.signOutTitle,
        body: tr.signOutBody,
        confirm: tr.signOut,
      );
      if (ok) ref.read(sessionProvider.notifier).signOut();
    }

    return DemoScaffold(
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
                onPressed: () => context.go('/settings/family'),
                child: Text(tr.manageFamily),
              ),
            ),
          ),
        if (mock)
          SectionCard(
            title: tr.demoTitle,
            icon: Icons.science_outlined,
            color: AppColors.demoSoft,
            subtitle: tr.demoBody,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (account.isPatient)
                  OutlinedButton(
                    key: const Key('demo-age-plan'),
                    onPressed: () => runMutation(
                      context,
                      ref,
                      (r) => r.demo.agePlan(5),
                      success: tr.demoAgePlanDone,
                    ),
                    child: Text(tr.demoAgePlan),
                  ),
                OutlinedButton(
                  key: const Key('demo-reset'),
                  onPressed: () async {
                    final ok = await confirmDialog(
                      context,
                      title: tr.demoResetTitle,
                      body: tr.demoResetBody,
                      confirm: tr.demoReset,
                    );
                    if (!ok || !context.mounted) return;
                    await runMutation(context, ref, (r) => r.demo.resetDemo());
                    ref.read(sessionProvider.notifier).signOut();
                  },
                  child: Text(tr.demoReset),
                ),
              ],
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
