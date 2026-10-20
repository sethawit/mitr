import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../data/models/account.dart';
import '../../data/models/vault.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../care/care_hub_screen.dart';
import '../family/family_home_screen.dart';

/// A row that opens another screen.
class LinkTile extends StatelessWidget {
  const LinkTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(18),
    child: ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      leading: IconTile(icon),
      title: Text(title),
      subtitle: Text(subtitle),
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
        Text(
          tr.supportIntro,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        LinkTile(
          key: const Key('support-emotional'),
          icon: Icons.spa_outlined,
          title: tr.supportEmotional,
          subtitle: tr.supportEmotionalBody,
          onTap: () => context.go('/plan/therapy'),
        ),
        LinkTile(
          key: const Key('support-after-loss'),
          icon: Icons.fact_check_outlined,
          title: tr.supportAfterLoss,
          subtitle: tr.supportAfterLossBody,
          onTap: () => context.go('/care/tasks'),
        ),
        LinkTile(
          key: const Key('support-claims'),
          icon: Icons.receipt_long_outlined,
          title: tr.supportClaims,
          subtitle: tr.supportClaimsBody,
          onTap: () => context.go('/claims'),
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

/// Family view home: pick whose family you are looking at. Your own
/// family is the Command Center; someone who shares with you opens their
/// family home, limited to what they shared.
class FamilyDashboardScreen extends ConsumerWidget {
  const FamilyDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountProvider)!;
    final selected = ref.watch(selectedPersonProvider);
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PersonPicker(account: account, selected: selected),
        const SizedBox(height: 12),
        const _QuickActions(),
      ],
    );
    if (selected == null) return CareHubScreen(header: header);
    return FamilyHomeScreen(header: header);
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (key, icon, label, route) in [
          ('qa-protect', Icons.shield_outlined, tr.qaProtect, '/market'),
          ('qa-invite', Icons.person_add_alt, tr.qaInvite, '/members'),
          (
            'qa-policies',
            Icons.policy_outlined,
            tr.qaPolicies,
            '/family-insurance',
          ),
          ('qa-help', Icons.support_agent, tr.qaHelp, '/support'),
        ])
          ActionChip(
            key: Key(key),
            avatar: Icon(icon, size: 18),
            label: Text(label),
            onPressed: () => context.go(route),
          ),
      ],
    );
  }
}

/// "Looking at": my own family, or one of the people who share with me.
class PersonPicker extends ConsumerWidget {
  const PersonPicker({
    super.key,
    required this.account,
    required this.selected,
  });

  final Account account;
  final String? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final caring = account.caringFor;
    if (caring.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          key: const Key('pick-me'),
          label: Text(tr.familyMine),
          selected: selected == null,
          onSelected: (_) =>
              ref.read(selectedPersonProvider.notifier).select(null),
        ),
        for (final c in caring)
          ChoiceChip(
            key: Key('pick-${c.personId}'),
            label: Text(c.name),
            selected: selected == c.personId,
            onSelected: (_) =>
                ref.read(selectedPersonProvider.notifier).select(c.personId),
          ),
      ],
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
    void go(AppView view, String route) {
      ref.read(viewProvider.notifier).set(view);
      context.go(route);
    }

    final goals = [
      (
        'goal-myself',
        Icons.shield_outlined,
        tr.goalMyself,
        tr.goalMyselfBody,
        AppView.individual,
        '/protection',
      ),
      (
        'goal-loved',
        Icons.family_restroom,
        tr.goalLoved,
        tr.goalLovedBody,
        AppView.family,
        '/members',
      ),
      (
        'goal-organise',
        Icons.folder_open_outlined,
        tr.goalOrganise,
        tr.goalOrganiseBody,
        AppView.individual,
        '/protection',
      ),
      (
        'goal-future',
        Icons.edit_note,
        tr.goalFuture,
        tr.goalFutureBody,
        AppView.individual,
        '/plan',
      ),
      (
        'goal-support',
        Icons.support_agent,
        tr.goalSupport,
        tr.goalSupportBody,
        AppView.individual,
        '/support',
      ),
    ];
    return PageScaffold(
      title: tr.goalTitle,
      children: [
        Text(tr.goalQuestion, style: t.headlineSmall),
        Text(
          tr.goalHint,
          style: t.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        for (final (key, icon, title, body, view, route) in goals)
          LinkTile(
            key: Key(key),
            icon: icon,
            title: title,
            subtitle: body,
            onTap: () => go(view, route),
          ),
      ],
    );
  }
}
