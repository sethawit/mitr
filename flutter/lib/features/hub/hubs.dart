import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/common.dart';
import '../../data/models/vault.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// A row that opens another screen.
class LinkTile extends StatelessWidget {
  const LinkTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(18),
    child: ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      leading: IconTile(icon),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

/// Support: emotional support, after-loss help, claims, and a person to
/// talk to. Crisis numbers are always on screen.
class SupportScreen extends ConsumerWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return PageScaffold(
      title: tr.navSupport,
      children: [
        TileGroup(
          children: [
            LinkTile(
              key: const Key('support-emotional'),
              icon: Icons.spa_outlined,
              title: tr.supportEmotional,
              onTap: () => context.go('/family/therapy'),
            ),
            LinkTile(
              key: const Key('support-after-loss'),
              icon: Icons.fact_check_outlined,
              title: tr.supportAfterLoss,
              onTap: () => context.go('/family/tasks'),
            ),
            LinkTile(
              key: const Key('support-claims'),
              icon: Icons.receipt_long_outlined,
              title: tr.supportClaims,
              onTap: () => context.go('/claims'),
            ),
          ],
        ),
        SectionCard(
          key: const Key('support-person'),
          title: tr.supportPerson,
          icon: Icons.support_agent,
          subtitle: tr.supportPersonBody,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const TeamContact(),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.tonal(
                  key: const Key('support-ask'),
                  onPressed: () => runMutation(
                    context,
                    ref,
                    (r) => r.services.request(ServiceKind.concierge),
                    success: tr.supportAsked,
                  ),
                  child: Text(tr.supportAsk),
                ),
              ),
            ],
          ),
        ),
        const CrisisCard(),
      ],
    );
  }
}

/// Mitr is not an emergency or crisis service; these numbers are.
class CrisisCard extends StatelessWidget {
  const CrisisCard({super.key});

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    return SectionCard(
      key: const Key('crisis'),
      title: tr.crisisTitle,
      icon: Icons.health_and_safety_outlined,
      color: AppColors.dangerSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KeyValueRow(tr.crisisMental, '1323', mono: true),
          KeyValueRow(tr.crisisEmergency, '1669', mono: true),
        ],
      ),
    );
  }
}

/// After sign-up: what do you want to do first?
class GoalScreen extends ConsumerWidget {
  const GoalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final goals = [
      (
        'goal-myself',
        Icons.shield_outlined,
        tr.goalMyself,
        tr.goalMyselfBody,
        '/protection',
      ),
      (
        'goal-loved',
        Icons.family_restroom,
        tr.goalLoved,
        tr.goalLovedBody,
        '/family/members',
      ),
      (
        'goal-organise',
        Icons.folder_open_outlined,
        tr.goalOrganise,
        tr.goalOrganiseBody,
        '/protection',
      ),
      (
        'goal-future',
        Icons.edit_note,
        tr.goalFuture,
        tr.goalFutureBody,
        '/plan',
      ),
      (
        'goal-support',
        Icons.support_agent,
        tr.goalSupport,
        tr.goalSupportBody,
        '/support',
      ),
    ];
    return PageScaffold(
      title: tr.goalTitle,
      children: [
        Text(tr.goalQuestion, style: t.headlineSmall),
        for (final (key, icon, title, body, route) in goals)
          LinkTile(
            key: Key(key),
            icon: icon,
            title: title,
            subtitle: body,
            onTap: () => context.go(route),
          ),
      ],
    );
  }
}
