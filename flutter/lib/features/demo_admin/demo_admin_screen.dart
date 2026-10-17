import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/mock/seed.dart';
import '../../data/models/people.dart';
import '../../theme/app_theme.dart';
import '../../l10n/l10n.dart';

/// Clearly separated demo controls. Not a clinical feature.
class DemoAdminScreen extends ConsumerWidget {
  const DemoAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final patient = ref.watch(patientProvider(DemoIds.patient));
    final mode = ref.watch(apiModeProvider);
    final config = ref.watch(initialConfigProvider);

    return DemoScaffold(
      title: tr.adminTitle,
      children: [
        InfoBanner(
          tr.adminBanner,
          icon: Icons.admin_panel_settings_outlined,
          color: AppColors.demo,
        ),
        AsyncBody(
          value: patient,
          builder: (p) => SectionCard(
            title: tr.deathEventTitle,
            icon: Icons.event_note,
            subtitle: tr.adminPatientNominee(
              p.displayName,
              demoUserFor(UserRole.caregiver).name,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  p.deathVerifiedAt == null
                      ? tr.adminNoEvent
                      : tr.adminSimulatedAt(fmtDateTime(p.deathVerifiedAt)),
                ),
                const SizedBox(height: 12),
                if (p.deathVerifiedAt == null)
                  FilledButton.icon(
                    key: const Key('simulate-death'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.wishes,
                    ),
                    onPressed: () async {
                      final ok = await confirmDialog(
                        context,
                        title: 'Death verification received (SIMULATED)',
                        body: tr.simulateDeathBody(fmtDateTime(DateTime.now())),
                        confirm: tr.simulateEvent,
                      );
                      if (ok && context.mounted) {
                        await runMutation(
                          context,
                          ref,
                          (r) => r.demo.simulateVerifiedDeath(p.id),
                          success: tr.eventSimulated,
                        );
                      }
                    },
                    icon: const Icon(Icons.play_arrow),
                    label: const Text(
                      'Death verification received (SIMULATED)',
                    ),
                  )
                else
                  OutlinedButton.icon(
                    key: const Key('clear-death'),
                    onPressed: () => runMutation(
                      context,
                      ref,
                      (r) => r.demo.clearSimulatedDeath(p.id),
                      success: tr.eventCleared,
                    ),
                    icon: const Icon(Icons.undo),
                    label: Text(tr.clearEvent),
                  ),
              ],
            ),
          ),
        ),
        SectionCard(
          title: tr.apiConnection,
          icon: Icons.settings_ethernet,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KeyValueRow(tr.mode, mode.name),
              KeyValueRow('API_BASE_URL', config.apiBaseUrl),
              KeyValueRow(
                'Dev token',
                config.devAuthToken == null ? tr.notSet : tr.isSet,
              ),
              const SizedBox(height: 8),
              SegmentedButton<ApiMode>(
                segments: const [
                  ButtonSegment(value: ApiMode.mock, label: Text('mock')),
                  ButtonSegment(value: ApiMode.remote, label: Text('remote')),
                ],
                selected: {mode},
                onSelectionChanged: (s) =>
                    ref.read(apiModeProvider.notifier).set(s.first),
              ),
              const SizedBox(height: 4),
              Text(tr.modesNotMixed),
            ],
          ),
        ),
        SectionCard(
          title: tr.resetDemo,
          icon: Icons.restart_alt,
          child: FilledButton.tonalIcon(
            key: const Key('reset-demo'),
            onPressed: () async {
              final ok = await confirmDialog(
                context,
                title: tr.resetDemoQ,
                body: tr.resetBody,
                confirm: tr.reset,
              );
              if (ok && context.mounted) {
                await runMutation(
                  context,
                  ref,
                  (r) => r.demo.resetDemo(),
                  success: tr.demoReset,
                );
              }
            },
            icon: const Icon(Icons.restart_alt),
            label: Text(tr.resetDemo),
          ),
        ),
      ],
    );
  }
}
