import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/insurance.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../hub/hubs.dart';

String claimKindLabel(AppLocalizations tr, String k) => switch (k) {
  'death' => tr.claimDeath,
  'illness' => tr.claimIllness,
  'accident' => tr.claimAccident,
  _ => tr.claimHospital,
};

String claimStatusLabel(AppLocalizations tr, String s) => switch (s) {
  'submitted' => tr.claimSubmitted,
  'more_documents' => tr.claimMoreDocs,
  'paid' => tr.claimPaid,
  'declined' => tr.claimDeclined,
  'closed' => tr.claimClosed,
  _ => tr.claimPreparing,
};

/// Claims on the policies I can see: what to gather, and where each stands.
class ClaimsScreen extends ConsumerWidget {
  const ClaimsScreen({super.key, this.policyId});

  /// Opens the start form for this policy straight away.
  final String? policyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return PageScaffold(
      title: tr.supportClaims,
      children: [
        Text(
          tr.claimsIntro,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        AsyncBody(
          value: ref.watch(claimsProvider),
          builder: (claims) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (claims.isEmpty)
                EmptyState(tr.claimsEmpty, icon: Icons.receipt_long_outlined),
              for (final c in claims) _ClaimCard(claim: c),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            key: const Key('claim-start'),
            onPressed: () => startClaim(context, ref, policyId: policyId),
            icon: const Icon(Icons.add),
            label: Text(tr.claimStart),
          ),
        ),
        const CrisisCard(),
      ],
    );
  }
}

/// Pick the policy (unless given) and the kind of claim, then start it.
Future<void> startClaim(
  BuildContext context,
  WidgetRef ref, {
  String? policyId,
}) async {
  final tr = context.l10n;
  final policies = await ref.read(policiesProvider.future);
  if (!context.mounted) return;
  if (policies.isEmpty) {
    showMessage(ScaffoldMessenger.of(context), tr.claimNeedsPolicy);
    return;
  }
  var picked = policyId ?? policies.first.id;
  var kind = 'death';
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, set) => AlertDialog(
        title: Text(tr.claimStart),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              isExpanded: true,
              key: const Key('claim-policy'),
              initialValue: picked,
              decoration: InputDecoration(labelText: tr.policyTitle),
              items: [
                for (final p in policies)
                  DropdownMenuItem(
                    value: p.id,
                    child: Text(p.product.isEmpty ? p.insurerName : p.product),
                  ),
              ],
              onChanged: (v) => set(() => picked = v ?? picked),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              isExpanded: true,
              key: const Key('claim-kind'),
              initialValue: kind,
              decoration: InputDecoration(labelText: tr.claimKind),
              items: [
                for (final k in claimKinds)
                  DropdownMenuItem(
                    value: k,
                    child: Text(claimKindLabel(tr, k)),
                  ),
              ],
              onChanged: (v) => set(() => kind = v ?? kind),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.cancel),
          ),
          FilledButton(
            key: const Key('claim-start-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.claimStart),
          ),
        ],
      ),
    ),
  );
  if (ok != true || !context.mounted) return;
  await runMutation(
    context,
    ref,
    (r) => r.insurance.startClaim(picked, kind),
    success: tr.claimStarted,
  );
}

class _ClaimCard extends ConsumerWidget {
  const _ClaimCard({required this.claim});

  final ClaimCase claim;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final c = claim;
    return SectionCard(
      key: Key('claim-${c.id}'),
      title: '${claimKindLabel(tr, c.kind)} · ${c.policyName}',
      subtitle: tr.claimBy(c.claimantName, c.gathered, c.tasks.length),
      icon: Icons.receipt_long_outlined,
      trailing: StatusChip(
        claimStatusLabel(tr, c.status),
        color: c.status == 'paid' ? AppColors.accent : AppColors.peachDeep,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (c.claimPhone.isNotEmpty)
            KeyValueRow(
              tr.claimInsurerContact,
              '${c.insurerName} · ${c.claimPhone}',
            ),
          if (c.claimInstructions.isNotEmpty)
            KeyValueRow(tr.policyClaimInstructions, c.claimInstructions),
          for (final task in c.tasks)
            CheckboxListTile(
              key: Key('claim-task-${task.id}'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: task.isDone,
              title: Text(task.title, style: t.bodyMedium),
              onChanged: (v) => runMutation(
                context,
                ref,
                (r) => r.care.updateTask(
                  task.id,
                  status: v == true ? 'done' : 'todo',
                ),
              ),
            ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            isExpanded: true,
            key: Key('claim-status-${c.id}'),
            initialValue: c.status,
            decoration: InputDecoration(labelText: tr.claimStatus),
            items: [
              for (final s in claimStatuses)
                DropdownMenuItem(
                  value: s,
                  child: Text(claimStatusLabel(tr, s)),
                ),
            ],
            onChanged: (v) {
              if (v == null || v == c.status) return;
              runMutation(
                context,
                ref,
                (r) => r.insurance.updateClaim(c.id, status: v),
              );
            },
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: c.helpRequested
                ? Text(tr.claimHelpAsked, style: t.bodySmall)
                : TextButton.icon(
                    key: Key('claim-help-${c.id}'),
                    icon: const Icon(Icons.support_agent),
                    label: Text(tr.claimAskHelp),
                    onPressed: () => runMutation(
                      context,
                      ref,
                      (r) => r.insurance.askClaimHelp(c.id),
                      success: tr.supportAsked,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
