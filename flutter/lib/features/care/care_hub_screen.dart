import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/care.dart';
import '../../data/models/funeral.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// The Family tab: invite the family first, then what to share with them
/// and the support arranged for them.
class CareHubScreen extends ConsumerWidget {
  const CareHubScreen({super.key, this.header});

  /// Shown first, e.g. the Family view's person picker.
  final Widget? header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    return PageScaffold(
      title: tr.navFamily,
      children: [
        ?header,
        AsyncBody(
          value: ref.watch(membersProvider),
          builder: (members) => SectionCard(
            key: const Key('care-family'),
            title: tr.familyIntro,
            icon: Icons.family_restroom,
            color: AppColors.accentSoft,
            subtitle: members.isEmpty
                ? tr.familyNone
                : tr.careMembers(
                    '${members.where((m) => m.joined).length}',
                    '${members.length}',
                  ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final m in members.take(4))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      '${m.name} · ${m.relation}',
                      style: t.bodyMedium,
                    ),
                  ),
                const SizedBox(height: 6),
                FilledButton.icon(
                  key: const Key('care-manage-family'),
                  onPressed: () => context.go('/care/members'),
                  icon: const Icon(Icons.person_add_alt),
                  label: Text(
                    members.isEmpty ? tr.familyInviteButton : tr.manageFamily,
                  ),
                ),
              ],
            ),
          ),
        ),
        _Links(
          links: [
            (Icons.folder_outlined, tr.documentsTitle, '/care/vault'),
            (Icons.spa_outlined, tr.lpTherapy, '/care/therapy'),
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
  const FamilyLinks({super.key, required this.view});

  final FamilyView view;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final can = view.can;
    return _Links(
      links: [
        if (view.openFiles > 0 || can('documents') || can('vault'))
          (Icons.lock_outline, tr.vaultTitle, '/care/vault'),
        if (can('plan'))
          (Icons.favorite_border, tr.wishesTitle, '/care/wishes'),
        if (can('legacy'))
          (Icons.mail_outline, tr.forYouTitle, '/care/for-you'),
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
    'task_claimed' => tr.actTaskClaimed(x),
    'task_released' => tr.actTaskReleased(x),
    'task_cancelled' => tr.actTaskCancelled(x),
    'task_changed' => tr.actTaskChanged(x),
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
