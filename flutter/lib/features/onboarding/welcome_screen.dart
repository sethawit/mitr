import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/motion.dart';
import '../../data/models/account.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// First screen: patient or family member.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    void pick(AccountRole role) {
      ref.read(draftProvider.notifier).setRole(role);
      context.go(role == AccountRole.patient ? '/intro' : '/join');
    }

    return PageScaffold(
      title: tr.welcomeEyebrow,
      showLanguage: true,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                Text(
                  tr.brandName,
                  style: typeStyle(
                    34,
                    500,
                    height: 1.1,
                    letterSpacing: -0.6,
                    color: AppColors.accent,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(tr.brandTagline, style: t.titleSmall),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(tr.welcomeTitle, style: t.headlineMedium),
            const SizedBox(height: 10),
            Text(
              tr.welcomeBody,
              style: t.bodyLarge?.copyWith(color: AppColors.inkMuted),
            ),
          ],
        ),
        Text(tr.welcomeWho, style: t.titleMedium),
        _RoleCard(
          key: const Key('role-patient'),
          icon: Icons.favorite_outline,
          title: tr.welcomePatient,
          body: tr.welcomePatientBody,
          onTap: () => pick(AccountRole.patient),
        ),
        _RoleCard(
          key: const Key('role-family'),
          icon: Icons.family_restroom,
          tint: AppColors.peachSoft,
          iconColor: AppColors.peachDeep,
          title: tr.welcomeFamily,
          body: tr.welcomeFamilyBody,
          onTap: () => pick(AccountRole.family),
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(tr.haveAccount),
            TextButton(
              key: const Key('welcome-signin'),
              onPressed: () => context.go('/signin'),
              child: Text(tr.signIn),
            ),
          ],
        ),
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
    this.tint = AppColors.accentSoft,
    this.iconColor = AppColors.accent,
  });

  final IconData icon;
  final Color tint;
  final Color iconColor;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Pressable(
      borderRadius: 20,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            IconTile(icon, size: 44, color: iconColor, background: tint),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.titleMedium),
                  const SizedBox(height: 2),
                  Text(body, style: t.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward, color: AppColors.inkMuted),
          ],
        ),
      ),
    );
  }
}
