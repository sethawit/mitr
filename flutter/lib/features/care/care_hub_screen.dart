import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/care.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// The patient's Family Command Center: who coordinates, what is open, what
/// happened, and the shared places (LifeVault, wishes, remembrance).
class CareHubScreen extends ConsumerWidget {
  const CareHubScreen({super.key, this.header});

  /// Shown first, e.g. the Family view's person picker.
  final Widget? header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    return PageScaffold(
      title: tr.careTitle,
      children: [
        ?header,
        AsyncBody(
          value: ref.watch(membersProvider),
          builder: (members) {
            final coordinator = members
                .where((m) => m.isCoordinator)
                .firstOrNull;
            return SectionCard(
              key: const Key('care-family'),
              title: tr.careFamily,
              icon: Icons.family_restroom,
              subtitle: coordinator == null
                  ? tr.careNoCoordinator
                  : tr.careCoordinator(coordinator.name),
              trailing: OutlinedButton(
                key: const Key('care-manage-family'),
                onPressed: () => context.go('/members'),
                child: Text(tr.manageFamily),
              ),
              child: Text(
                tr.careMembers(
                  '${members.where((m) => m.joined).length}',
                  '${members.length}',
                ),
                style: t.bodySmall,
              ),
            );
          },
        ),
        AsyncBody(
          value: ref.watch(tasksProvider),
          builder: (tasks) {
            final open = tasks.where((x) => !x.isDone).toList();
            return SectionCard(
              key: const Key('care-tasks'),
              title: tr.tasksTitle,
              icon: Icons.task_alt,
              subtitle: tr.careTasksOpen('${open.length}'),
              trailing: FilledButton.tonal(
                key: const Key('care-open-tasks'),
                onPressed: () => context.go('/care/tasks'),
                child: Text(tr.open),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final x in open.take(3))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text('•  ${x.title}', style: t.bodyMedium),
                    ),
                ],
              ),
            );
          },
        ),
        _Links(
          links: [
            (Icons.lock_outline, tr.vaultTitle, '/care/vault'),
            (Icons.favorite_border, tr.wishesTitle, '/care/wishes'),
            (Icons.local_florist_outlined, tr.memorialTitle, '/care/memorial'),
            (Icons.history, tr.activityTitle, '/care/activity'),
          ],
        ),
      ],
    );
  }
}

/// Places to go, each a card row.
class _Links extends StatelessWidget {
  const _Links({required this.links});

  final List<(IconData, String, String)> links;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (icon, title, path) in links) ...[
          Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            child: ListTile(
              key: Key('link-$path'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              leading: IconTile(icon),
              title: Text(title),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(path),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

/// Places a family member may open, filtered by what the patient shared.
class FamilyLinks extends StatelessWidget {
  const FamilyLinks({super.key, required this.can});

  final bool Function(String category) can;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    return _Links(
      links: [
        if (can('documents') || can('vault'))
          (Icons.lock_outline, tr.vaultTitle, '/care/vault'),
        if (can('plan'))
          (Icons.favorite_border, tr.wishesTitle, '/care/wishes'),
        if (can('legacy'))
          (Icons.mail_outline, tr.forYouTitle, '/care/for-you'),
        if (can('legacy'))
          (Icons.local_florist_outlined, tr.memorialTitle, '/care/memorial'),
        (Icons.history, tr.activityTitle, '/care/activity'),
      ],
    );
  }
}

class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    return PageScaffold(
      title: tr.activityTitle,
      children: [
        AsyncBody(
          value: ref.watch(activityProvider),
          builder: (items) => items.isEmpty
              ? EmptyState(tr.activityEmpty, icon: Icons.history)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final a in items)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const IconTile(Icons.circle_outlined),
                        title: Text(activityText(tr, a)),
                        subtitle: Text(
                          '${a.actor} · ${fmtDateTime(a.at)}',
                          style: t.bodySmall,
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

/// One line for a feed entry, in the reader's language.
String activityText(AppLocalizations tr, ActivityItem a) {
  final x = a.text;
  return switch (a.kind) {
    'task_added' => tr.actTaskAdded(x),
    'task_done' => tr.actTaskDone(x),
    'task_todo' => tr.actTaskReopened(x),
    'checklist_added' => tr.actChecklist,
    'member_invited' => tr.actInvited(x),
    'coordinator_named' => tr.actCoordinator(x),
    'passing_reported' => tr.actPassingReported,
    'passing_verified' => tr.actPassingVerified,
    'passing_report_cleared' => tr.actPassingCleared,
    'file_added' => tr.actFileAdded(x),
    'vault_item_added' => tr.actVaultAdded(x),
    'wishes_approved' => tr.actWishes,
    'memorial_published' => tr.actMemorial,
    'partner_accepted' => tr.actPartnerAccepted,
    'partner_declined' => tr.actPartnerDeclined,
    _ when a.kind.startsWith('case_') => tr.actCaseStep,
    _ when a.kind.startsWith('request_') => tr.actRequest,
    _ => x,
  };
}
