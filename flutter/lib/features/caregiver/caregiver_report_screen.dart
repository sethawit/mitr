import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../symptoms/check_in_card.dart';
import '../symptoms/symptom_form.dart';

/// Caregiver-authored observations. Stored with caregiver attribution and
/// never overwrites patient notes.
class CaregiverReportScreen extends ConsumerWidget {
  const CaregiverReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pid = ref.watch(currentUserProvider).patientId!;
    final patient = ref.watch(patientProvider(pid));
    return DemoScaffold(
      title: 'รายงานจากผู้ดูแล',
      children: [
        const InfoBanner(
          'รายงานของคุณจะถูกบันทึกแยกจากของผู้ป่วย และแสดงชื่อคุณเป็นผู้รายงาน',
        ),
        CheckInCard(patientId: pid),
        SectionCard(
          title: 'รายงานอาการ / สิ่งที่สังเกตเห็น',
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
