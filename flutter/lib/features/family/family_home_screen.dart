import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/funeral.dart';
import '../../data/models/vault.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../funeral/funeral_screen.dart';
import '../care/care_hub_screen.dart';
import '../therapy/therapy_screen.dart';

/// A family member's command center: the case after a passing, their
/// tasks, the coordinator's brief, and what the patient shared with them.
class FamilyHomeScreen extends ConsumerWidget {
  const FamilyHomeScreen({super.key, this.header});

  /// Shown first, e.g. the Family view's person picker.
  final Widget? header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    return PageScaffold(
      title: tr.navHome,
      children: [
        ?header,
        AsyncBody(
          value: ref.watch(familyViewProvider),
          builder: (v) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(tr.familyHomeTitle(v.patientName), style: t.headlineSmall),
              const SizedBox(height: 6),
              Text(
                v.isCoordinator
                    ? tr.familyCoordinatorIntro
                    : tr.familyHomeIntro,
                style: t.bodyMedium?.copyWith(color: AppColors.inkMuted),
              ),
              const SizedBox(height: 14),
              if (v.passingStatus != 'none') ...[
                _CaseCard(view: v),
                const SizedBox(height: 14),
              ],
              if (v.can('tasks')) ...[
                SectionCard(
                  key: const Key('family-tasks'),
                  title: tr.tasksTitle,
                  icon: Icons.task_alt,
                  subtitle: v.myOpenTasks == 0
                      ? tr.familyNoTasks
                      : tr.familyMyTasks('${v.myOpenTasks}'),
                  trailing: FilledButton.tonal(
                    key: const Key('family-open-tasks'),
                    onPressed: () => context.go('/care/tasks'),
                    child: Text(tr.open),
                  ),
                  child: const SizedBox.shrink(),
                ),
                const SizedBox(height: 14),
              ],
              const BriefCard(),
              const SizedBox(height: 14),
              if (v.can('funeral')) ...[
                _VendorCard(
                  key: const Key('family-temple'),
                  kind: VendorKind.temple,
                  title: tr.familyPlace,
                  vendor: v.temple,
                ),
                const SizedBox(height: 14),
                _VendorCard(
                  key: const Key('family-bodycare'),
                  kind: VendorKind.coffin,
                  title: tr.familyCompany,
                  vendor: v.bodyCare,
                ),
                if (v.temple != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    v.paid
                        ? tr.familyPaid
                        : v.confirmed
                        ? tr.familyConfirmed
                        : tr.familyNotPaid,
                    style: t.bodySmall,
                  ),
                ],
                const SizedBox(height: 14),
              ],
              if (v.therapy.isNotEmpty) ...[
                Text(tr.familyTherapyTitle, style: t.titleMedium),
                const SizedBox(height: 8),
                for (final p in v.therapy) ...[
                  TherapyPlanCard(plan: p),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 4),
              ],
              FamilyLinks(can: v.can),
              const SizedBox(height: 4),
              if (v.passingStatus == 'none') _PassingCard(),
              if (v.passingStatus == 'verified') ...[
                const SizedBox(height: 4),
                _GriefCard(),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// After a report: staff are checking. After verification: the steps.
class _CaseCard extends StatelessWidget {
  const _CaseCard({required this.view});

  final FamilyView view;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    if (view.passingStatus == 'reported') {
      return SectionCard(
        key: const Key('case-reported'),
        title: tr.caseReportedTitle,
        icon: Icons.support_agent,
        color: AppColors.peachSoft,
        subtitle: tr.caseReportedBody,
        child: const TeamContact(),
      );
    }
    final steps = view.caseSteps;
    final done = steps.where((s) => s.doneAt != null).length;
    return SectionCard(
      key: const Key('case-steps'),
      title: tr.caseTitle,
      icon: Icons.volunteer_activism_outlined,
      color: AppColors.accentSoft,
      subtitle: tr.caseProgress('$done', '${steps.length}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final s in steps)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(
                    s.doneAt != null
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    size: 20,
                    color: s.doneAt != null
                        ? AppColors.accent
                        : AppColors.inkFaint,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(caseStepLabel(tr, s.key), style: t.bodyMedium),
                  ),
                  if (s.doneAt != null)
                    Text(fmtDate(s.doneAt), style: t.bodySmall),
                ],
              ),
            ),
          const SizedBox(height: 8),
          const TeamContact(),
        ],
      ),
    );
  }
}

String caseStepLabel(AppLocalizations tr, String key) => switch (key) {
  'verified' => tr.stepVerified,
  'transport' => tr.stepTransport,
  'venue' => tr.stepVenue,
  'services' => tr.stepServices,
  'paperwork' => tr.stepPaperwork,
  _ => tr.stepClosed,
};

class _GriefCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return SectionCard(
      key: const Key('grief-support'),
      title: tr.griefTitle,
      icon: Icons.spa_outlined,
      subtitle: tr.griefBody,
      child: Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton(
          key: const Key('grief-request'),
          onPressed: () => runMutation(
            context,
            ref,
            (r) => r.services.request(ServiceKind.grief),
            success: tr.griefSent,
          ),
          child: Text(tr.griefAsk),
        ),
      ),
    );
  }
}

class _VendorCard extends StatelessWidget {
  const _VendorCard({
    super.key,
    required this.kind,
    required this.title,
    required this.vendor,
  });

  final VendorKind kind;
  final String title;
  final Vendor? vendor;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final v = vendor;
    return SectionCard(
      title: title,
      icon: kind.icon,
      child: v == null
          ? EmptyState(tr.familyNotChosen, icon: kind.icon)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(v.name, style: Theme.of(context).textTheme.titleMedium),
                if (v.detail != null)
                  Text(v.detail!, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 6),
                KeyValueRow(tr.familyArea, v.area),
                if (v.phone != null)
                  KeyValueRow(tr.familyPhone, v.phone, mono: true),
              ],
            ),
    );
  }
}

class _PassingCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return SectionCard(
      key: const Key('family-passing'),
      title: tr.passingTitle,
      icon: Icons.support_agent,
      color: AppColors.accentSoft,
      subtitle: tr.passingBody,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TeamContact(),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              key: const Key('passing-notify'),
              onPressed: () => _report(context, ref),
              icon: const Icon(Icons.call_outlined),
              label: Text(tr.passingNotify),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _report(BuildContext context, WidgetRef ref) async {
    final tr = context.l10n;
    var urgent = false;
    final note = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, set) => AlertDialog(
          title: Text(tr.passingConfirmTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr.passingConfirmBody),
              const SizedBox(height: 12),
              TextField(
                key: const Key('passing-note'),
                controller: note,
                minLines: 1,
                maxLines: 4,
                decoration: InputDecoration(labelText: tr.passingNote),
              ),
              SwitchListTile(
                key: const Key('passing-urgent'),
                contentPadding: EdgeInsets.zero,
                value: urgent,
                onChanged: (v) => set(() => urgent = v),
                title: Text(tr.passingUrgent),
                subtitle: Text(tr.passingUrgentBody),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(tr.cancel),
            ),
            FilledButton(
              key: const Key('passing-send'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(tr.passingNotify),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    await runMutation(
      context,
      ref,
      (r) => r.services.request(
        ServiceKind.passing,
        note: note.text.trim().isEmpty ? null : note.text.trim(),
        urgent: urgent,
      ),
      success: tr.passingSent,
    );
  }
}
