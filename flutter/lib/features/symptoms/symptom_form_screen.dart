import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import 'symptom_form.dart';
import '../../l10n/l10n.dart';

class SymptomFormScreen extends ConsumerWidget {
  const SymptomFormScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final pid = ref.watch(currentUserProvider).patientId!;
    final patient = ref.watch(patientProvider(pid));
    return DemoScaffold(
      title: tr.reportSymptomText,
      children: [
        AsyncBody(
          value: patient,
          builder: (p) => SymptomForm(
            patientId: pid,
            onChemotherapy: p.onChemotherapy,
            onSaved: () => context.go('/patient/symptoms'),
          ),
        ),
      ],
    );
  }
}
