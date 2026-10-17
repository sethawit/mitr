import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/widgets/common.dart';
import 'treatment_timeline_view.dart';
import '../../l10n/l10n.dart';

class TreatmentScreen extends ConsumerWidget {
  const TreatmentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final pid = ref.watch(currentUserProvider).patientId!;
    return DemoScaffold(
      title: tr.myTreatment,
      actions: [
        IconButton(
          key: const Key('export-treatment'),
          tooltip: tr.exportShare,
          icon: const Icon(Icons.ios_share),
          onPressed: () => showTreatmentExport(context, ref, pid),
        ),
      ],
      children: [
        InfoBanner(tr.treatmentBanner),
        TreatmentTimelineView(patientId: pid),
      ],
    );
  }
}
