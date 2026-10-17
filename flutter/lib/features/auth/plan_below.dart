import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../l10n/l10n.dart';
import '../plan/plan_widgets.dart';

/// The plan from onboarding, under the sign-up and sign-in forms, so people
/// see what they are keeping.
class PlanBelow extends ConsumerWidget {
  const PlanBelow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(draftProvider.select((d) => d.planReady))) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Eyebrow(context.l10n.yourPlanBelow),
        const SizedBox(height: 8),
        AsyncBody(
          value: ref.watch(draftStepProvider),
          builder: (step) =>
              step.isDone ? PlanPreview(step: step) : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
