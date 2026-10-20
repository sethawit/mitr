import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/session/session.dart';
import '../../data/models/account.dart';
import '../../data/mock/mock_store.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/motion.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// First screen: what Mitr is for, and whether you start for yourself or
/// for your family. Both lead to the same kind of account.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    void pick(AppView view) {
      ref.read(viewProvider.notifier).set(view);
      context.go('/signup');
    }

    return PageScaffold(
      title: tr.welcomeEyebrow,
      showLanguage: true,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
            const SizedBox(height: 28),
            Text(tr.welcomeTitle, style: t.headlineMedium),
            const SizedBox(height: 10),
            Text(
              tr.welcomeBody,
              style: t.bodyLarge?.copyWith(color: AppColors.inkMuted),
            ),
          ],
        ),
        if (ref.watch(mockStoreProvider) case final demo?)
          ..._demoPeople(context, ref, demo)
        else ...[
          Text(tr.welcomeWho, style: t.titleMedium),
          _RoleCard(
            key: const Key('start-individual'),
            icon: Icons.shield_outlined,
            title: tr.welcomeIndividual,
            body: tr.welcomeIndividualBody,
            onTap: () => pick(AppView.individual),
          ),
          _RoleCard(
            key: const Key('start-family'),
            icon: Icons.family_restroom,
            tint: AppColors.peachSoft,
            iconColor: AppColors.peachDeep,
            title: tr.welcomeFamilyStart,
            body: tr.welcomeFamilyStartBody,
            onTap: () => pick(AppView.family),
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton(
                key: const Key('welcome-explore'),
                onPressed: () => context.go('/explore'),
                child: Text(tr.exploreTitle),
              ),
              TextButton(
                key: const Key('welcome-join'),
                onPressed: () => context.go('/join'),
                child: Text(tr.welcomeHaveCode),
              ),
              TextButton(
                key: const Key('welcome-signin'),
                onPressed: () => context.go('/signin'),
                child: Text(tr.signIn),
              ),
            ],
          ),
        ],
      ],
    );
  }

  /// The offline demo has no sign-up: pick one of the demo people.
  List<Widget> _demoPeople(
    BuildContext context,
    WidgetRef ref,
    MockStore demo,
  ) {
    final tr = context.l10n;
    final roles = {
      'alex@example.com': (Icons.shield_outlined, tr.demoAlex),
      'ploy@example.com': (Icons.family_restroom, tr.demoPloy),
      'prasert@example.com': (Icons.elderly, tr.demoPrasert),
      'mali@example.com': (Icons.edit_note, tr.demoMali),
      'fah@example.com': (Icons.volunteer_activism_outlined, tr.demoFah),
      'namsai@example.com': (Icons.spa_outlined, tr.demoNamsai),
    };
    return [
      InfoBanner(tr.demoNote, icon: Icons.info_outline),
      Text(tr.demoPick, style: Theme.of(context).textTheme.titleMedium),
      for (final MapEntry(key: email, value: (icon, role)) in roles.entries)
        if (demo.people[email] case final Map person)
          _RoleCard(
            key: Key('demo-$email'),
            icon: icon,
            title: person['name'] as String,
            body: role,
            onTap: () => ref
                .read(sessionProvider.notifier)
                .signIn(
                  AuthSession(
                    account: Account.fromJson(
                      person['account'] as Map<String, dynamic>,
                    ),
                    token: '${MockStore.tokenPrefix}$email',
                  ),
                ),
          ),
      Wrap(
        spacing: 8,
        children: [
          TextButton(
            key: const Key('demo-signup'),
            onPressed: () => context.go('/signup'),
            child: Text(tr.demoOwnAccount),
          ),
          TextButton(
            key: const Key('welcome-explore'),
            onPressed: () => context.go('/explore'),
            child: Text(tr.exploreTitle),
          ),
        ],
      ),
    ];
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
