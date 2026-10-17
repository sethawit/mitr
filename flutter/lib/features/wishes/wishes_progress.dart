import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/queries.dart';
import '../../data/models/people.dart';
import '../../data/models/wishes.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// The four pieces that make up a documented wishes plan, derived from
/// repository data (never stored separately).
typedef WishesStep = ({String label, bool done});

List<WishesStep>? wishesSteps(WidgetRef ref, String pid, AppLocalizations tr) {
  final wish = ref.watch(wishProvider(pid));
  final lw = ref.watch(livingWillProvider(pid));
  final funeral = ref.watch(funeralProvider(pid));
  final access = ref.watch(accessProvider(pid));
  if (!wish.hasValue || !lw.hasValue || !funeral.hasValue || !access.hasValue) {
    return null;
  }
  return [
    (label: tr.stepValues, done: wish.value?.isConfirmed ?? false),
    (
      label: 'Living Will',
      done: lw.value!.status.index >= LivingWillStatus.readyToDiscuss.index,
    ),
    (label: tr.stepFuneral, done: funeral.value!.status == 'confirmed'),
    (
      label: tr.stepSharing,
      done: access.value!.any(
        (g) =>
            g.allows(ShareScope.careWishes) ||
            g.allows(ShareScope.funeralWishes),
      ),
    ),
  ];
}

/// Segmented progress bar for the four steps.
class WishesProgressBar extends StatelessWidget {
  const WishesProgressBar({super.key, required this.steps, this.dark = false});

  final List<WishesStep> steps;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final done = steps.where((s) => s.done).length;
    final t = Theme.of(context).textTheme;
    final muted = dark ? AppColors.heroMuted : AppColors.inkMuted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 0; i < steps.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: i < done ? 1 : 0),
                  duration: Duration(
                    milliseconds: reduceMotion(context) ? 1 : 700 + i * 120,
                  ),
                  curve: motionCurve,
                  builder: (context, v, _) => Container(
                    height: 6,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      color: dark
                          ? const Color(0xFF3A3631)
                          : AppColors.surfaceSunken,
                    ),
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: v,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          color: dark
                              ? const Color(0xFF8FC1AE)
                              : AppColors.accent,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 14,
          runSpacing: 4,
          children: [
            Text(
              '$done / ${steps.length}',
              style: monoStyle(
                size: 13,
                color: dark ? AppColors.heroInk : AppColors.ink,
                weight: 500,
              ),
            ),
            for (final s in steps)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    s.done ? Icons.check_circle : Icons.radio_button_unchecked,
                    size: 14,
                    color: s.done
                        ? (dark ? const Color(0xFF8FC1AE) : AppColors.accent)
                        : muted,
                  ),
                  const SizedBox(width: 4),
                  Text(s.label, style: t.bodySmall?.copyWith(color: muted)),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
