import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/demo/red_flag_rules.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/care.dart';
import '../../theme/app_theme.dart';
import '../../l10n/l10n.dart';

class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  AppLocalizations get tr => context.l10n;

  String? _status = 'open';

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final alerts = ref.watch(alertsProvider(null));
    final roster = ref.watch(rosterProvider);
    final names = {
      for (final r in roster.value ?? const <RosterItem>[])
        r.patient.id: r.patient.displayName,
    };

    return DemoScaffold(
      title: tr.alertInbox,
      maxWidth: 1000,
      children: [
        InfoBanner(
          '${tr.alertsDisclaimer}\n${tr.monitoringDisclaimer}',
          icon: Icons.schedule,
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final e in {
              'open': tr.filterOpen,
              null: tr.filterAll,
              for (final c in alertStatusCodes) c: alertStatusLabel(tr, c),
            }.entries)
              ChoiceChip(
                label: Text(e.value),
                selected: _status == e.key,
                onSelected: (_) => setState(() => _status = e.key),
              ),
          ],
        ),
        AsyncBody(
          value: alerts,
          builder: (list) {
            final shown = list.where((a) {
              if (_status == null) return true;
              if (_status == 'open') return a.isOpen;
              return a.status == _status;
            }).toList();
            if (shown.isEmpty) {
              return EmptyState(tr.noAlerts, icon: Icons.notifications_none);
            }
            return Column(
              children: [
                for (final a in shown)
                  _AlertCard(
                    alert: a,
                    patientName: names[a.patientId] ?? a.patientId,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _AlertCard extends ConsumerWidget {
  const _AlertCard({required this.alert, required this.patientName});

  final Alert alert;
  final String patientName;

  Future<void> _followUp(BuildContext context, WidgetRef ref) async {
    final tr = context.l10n;
    final c = TextEditingController(text: alert.followUpNote);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.followUp),
        content: TextField(
          key: const Key('followup-text'),
          controller: c,
          maxLines: 3,
          decoration: InputDecoration(hintText: tr.followUpHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.cancel),
          ),
          FilledButton(
            key: const Key('followup-save'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.save),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await runMutation(
        context,
        ref,
        (r) => r.clinic.updateAlert(alert.id, followUpNote: c.text.trim()),
        success: tr.followUpSaved,
      );
    }
    c.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final me = ref.watch(currentUserProvider);
    final color = switch (alert.severity) {
      'emergency' || 'high' => AppColors.warning,
      _ => AppColors.demo,
    };
    Future<void> set(String status) => runMutation(
      context,
      ref,
      (r) => r.clinic.updateAlert(
        alert.id,
        status: status,
        ownerId: alert.ownerId ?? me.id,
      ),
      success: tr.statusChangedTo(alertStatusLabel(tr, status)),
    );

    return Card(
      key: Key('alert-${alert.id}'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    patientName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                StatusChip(alertStatusLabel(tr, alert.status), color: color),
              ],
            ),
            const SizedBox(height: 8),
            Text(alertText(tr, alert)),
            const SizedBox(height: 4),
            Text(
              '${tr.createdAtRule(fmtDateTime(alert.createdAt), alert.ruleId)}'
              '${alert.sourceReportId == null ? '' : ' • ${tr.reportId(alert.sourceReportId!)}'}'
              '${alert.ownerId == null ? '' : ' • ${tr.ownerId(alert.ownerId!)}'}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (alert.followUpNote != null &&
                alert.followUpNote!.isNotEmpty) ...[
              const SizedBox(height: 8),
              InfoBanner(tr.followUpValue(alert.followUpNote!)),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (alert.status == 'new')
                  FilledButton(
                    key: Key('ack-${alert.id}'),
                    onPressed: () => set('acknowledged'),
                    child: Text(tr.acknowledge),
                  ),
                if (alert.status == 'acknowledged')
                  FilledButton(
                    key: Key('review-${alert.id}'),
                    onPressed: () => set('reviewed'),
                    child: Text(tr.alertStatusReviewed),
                  ),
                if (alert.isOpen)
                  OutlinedButton(
                    key: Key('close-${alert.id}'),
                    onPressed: () => set('closed'),
                    child: Text(tr.close),
                  ),
                OutlinedButton.icon(
                  key: Key('followup-${alert.id}'),
                  onPressed: () => _followUp(context, ref),
                  icon: const Icon(Icons.edit_note),
                  label: Text(tr.followUp),
                ),
                if (alert.ownerId != me.id)
                  TextButton(
                    onPressed: () => runMutation(
                      context,
                      ref,
                      (r) => r.clinic.updateAlert(alert.id, ownerId: me.id),
                      success: tr.assignedToYou,
                    ),
                    child: Text(tr.takeOwnership),
                  ),
                TextButton(
                  onPressed: () =>
                      context.go('/clinic/patients/${alert.patientId}'),
                  child: Text(tr.viewPatient),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
