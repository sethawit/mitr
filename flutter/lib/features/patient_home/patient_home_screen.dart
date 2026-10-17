import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/motion.dart';
import '../../theme/app_theme.dart';
import '../wishes/wishes_progress.dart';
import '../../l10n/l10n.dart';

class PatientHomeScreen extends ConsumerWidget {
  const PatientHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final pid = ref.watch(currentUserProvider).patientId!;
    final patient = ref.watch(patientProvider(pid));
    final t = Theme.of(context).textTheme;

    final greeting = AsyncBody(
      value: patient,
      builder: (p) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow(fmtDate(DateTime.now())),
          const SizedBox(height: 6),
          Text(
            tr.greeting(p.displayName.split(' ').take(1).join()),
            style: t.headlineSmall,
          ),
        ],
      ),
    );

    final actions = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: () => context.go('/patient/guide/articles'),
          icon: const Icon(Icons.menu_book_outlined, size: 20),
          label: Text(tr.careGuideTitle),
        ),
      ],
    );

    return DemoScaffold(
      title: tr.navHome,
      maxWidth: 1120,
      children: [
        greeting,
        LayoutBuilder(
          builder: (context, c) {
            final hero = _WishesHero(patientId: pid);
            final prepare = _PrepareCard(patientId: pid);
            if (c.maxWidth < 820) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [hero, const SizedBox(height: 14), prepare],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: hero),
                const SizedBox(width: 14),
                Expanded(flex: 2, child: prepare),
              ],
            );
          },
        ),
        actions,
      ],
    );
  }
}

/// Entry to the adaptive "prepare for when I am gone" questions.
class _PrepareCard extends ConsumerWidget {
  const _PrepareCard({required this.patientId});

  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return SectionCard(
      key: const Key('home-prepare'),
      title: tr.prepHomeTitle,
      icon: Icons.inventory_2_outlined,
      child: AsyncBody(
        value: ref.watch(preparationProvider(patientId)),
        builder: (s) {
          final (body, button) = s.isDone
              ? (tr.prepHomeDone('${s.plan.length}'), tr.prepViewPlanButton)
              : s.answers.isEmpty
              ? (tr.prepHomeStart, tr.prepStartButton)
              : (
                  tr.prepHomeInProgress('${s.answers.length}'),
                  tr.prepContinueButton,
                );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(body),
              const SizedBox(height: 12),
              LinearProgressIndicator(value: s.progress),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('home-prepare-open'),
                onPressed: () => context.go('/patient/prepare'),
                icon: const Icon(Icons.arrow_forward, size: 20),
                label: Text(button),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Dark, asymmetric "My Wishes" hero — the primary entry point.
class _WishesHero extends ConsumerWidget {
  const _WishesHero({required this.patientId});

  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final steps = wishesSteps(ref, patientId, tr);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.hero,
        borderRadius: BorderRadius.circular(28),
      ),
      clipBehavior: Clip.antiAlias,
      child: Pressable(
        key: const Key('home-my-wishes'),
        borderRadius: 28,
        onTap: () => context.go('/patient/wishes'),
        child: Stack(
          children: [
            Positioned(
              right: -40,
              top: -40,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0x14FFFFFF), width: 28),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(tr.heroEyebrow, color: AppColors.heroMuted),
                  const SizedBox(height: 14),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Text(
                      tr.promise,
                      style: t.headlineSmall?.copyWith(
                        color: AppColors.heroInk,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr.heroBody,
                    style: t.bodyMedium?.copyWith(color: AppColors.heroMuted),
                  ),
                  const SizedBox(height: 22),
                  if (steps != null)
                    WishesProgressBar(steps: steps, dark: true),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          tr.openMyWishes,
                          style: t.labelLarge?.copyWith(
                            color: AppColors.heroInk,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.arrow_forward,
                        size: 18,
                        color: AppColors.heroInk,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
