import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../symptoms/check_in_card.dart';
import '../symptoms/symptom_form.dart';
import '../../l10n/l10n.dart';

/// Caregiver-authored observations. Stored with caregiver attribution and
/// never overwrites patient notes.
class CaregiverReportScreen extends ConsumerWidget {
  const CaregiverReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final pid = ref.watch(currentUserProvider).patientId!;
    final patient = ref.watch(patientProvider(pid));
    return DemoScaffold(
      title: tr.caregiverReportTitle,
      children: [
        InfoBanner(tr.caregiverReportBanner),
        CheckInCard(patientId: pid),
        SectionCard(
          title: tr.caregiverReportSection,
          icon: Icons.edit_note,
          child: AsyncBody(
            value: patient,
            builder: (p) =>
                SymptomForm(patientId: pid, onChemotherapy: p.onChemotherapy),
          ),
        ),
      ],
    );
  }
}
