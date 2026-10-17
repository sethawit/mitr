import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/responsive_grid.dart';
import '../../theme/app_theme.dart';
import '../wishes/what_matters_card.dart';
import '../../l10n/l10n.dart';

/// Caregiver "Today" — also the responsive caregiver dashboard on Web.
class CaregiverTodayScreen extends ConsumerWidget {
  const CaregiverTodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final pid = ref.watch(currentUserProvider).patientId!;
    final patient = ref.watch(patientProvider(pid));
    final tasks = ref.watch(tasksProvider(pid));

    return DemoScaffold(
      title: tr.navToday,
      maxWidth: 1200,
      children: [
        AsyncBody(
          value: patient,
          builder: (p) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                tr.patientYouCareFor(p.displayName),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (p.deathVerifiedAt != null) ...[
                const SizedBox(height: 8),
                Card(
                  color: AppColors.wishesSoft,
                  child: ListTile(
                    key: const Key('after-death-banner'),
                    leading: const Icon(
                      Icons.volunteer_activism,
                      color: AppColors.wishes,
                    ),
                    title: Text(tr.deathBannerTitle),
                    subtitle: Text(
                      tr.deathBannerSubtitle(fmtDateTime(p.deathVerifiedAt)),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/caregiver/after-death'),
                  ),
                ),
              ],
            ],
          ),
        ),
        ResponsiveGrid(
          children: [
            WhatMattersCard(patientId: pid),
            SectionCard(
              title: tr.afterDeathTitle,
              icon: Icons.checklist,
              trailing: TextButton(
                onPressed: () => context.go('/caregiver/tasks'),
                child: Text(tr.openList),
              ),
              child: AsyncBody(
                value: tasks,
                builder: (list) {
                  if (list.isEmpty) return Text(tr.noAfterDeathTasks);
                  final done = list.where((t) => t.isComplete).length;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(tr.doneNofM('$done', '${list.length}')),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(value: done / list.length),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
