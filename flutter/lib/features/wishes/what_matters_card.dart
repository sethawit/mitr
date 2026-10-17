import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../theme/app_theme.dart';
import '../../l10n/l10n.dart';

/// "What matters to me" summary. Shared with caregivers/clinicians only when
/// the patient grants `care_wishes`; others see a permission notice.
class WhatMattersCard extends ConsumerWidget {
  const WhatMattersCard({super.key, required this.patientId});

  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final wish = ref.watch(wishProvider(patientId));
    return SectionCard(
      key: const Key('what-matters-card'),
      title: tr.whatMattersTitle,
      icon: Icons.favorite,
      color: AppColors.wishesSoft,
      child: AsyncBody(
        value: wish,
        builder: (w) {
          if (w == null || w.summary.isEmpty) {
            return Text(tr.noConfirmedSummary);
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(w.summary),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  StatusChip(
                    w.isConfirmed ? tr.confirmedByPatient : tr.statusDraft,
                    color: AppColors.wishes,
                  ),
                  StatusChip(tr.versionN('${w.version}')),
                  StatusChip(
                    w.summarySource == 'ai' ? tr.aiDraft : tr.templateSummary,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                tr.updatedAt(fmtDateTime(w.updatedAt)),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          );
        },
      ),
    );
  }
}
