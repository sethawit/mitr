import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/widgets/common.dart';
import 'treatment_timeline_view.dart';

class TreatmentScreen extends ConsumerWidget {
  const TreatmentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pid = ref.watch(currentUserProvider).patientId!;
    return DemoScaffold(
      title: 'การรักษาของฉัน',
      actions: [
        IconButton(
          key: const Key('export-treatment'),
          tooltip: 'ส่งออก / แชร์',
          icon: const Icon(Icons.ios_share),
          onPressed: () => showTreatmentExport(context, ref, pid),
        ),
      ],
      children: [
        const InfoBanner(
          'ข้อมูลการรักษาแสดงแบบอ่านอย่างเดียว ป้าย "Mock FHIR" หมายถึงข้อมูลจำลองจากระบบโรงพยาบาล',
        ),
        TreatmentTimelineView(patientId: pid),
      ],
    );
  }
}
