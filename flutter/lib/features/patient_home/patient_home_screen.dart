import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/motion.dart';
import '../../data/models/care.dart';
import '../../theme/app_theme.dart';
import '../symptoms/check_in_card.dart';
import '../wishes/wishes_progress.dart';

class PatientHomeScreen extends ConsumerWidget {
  const PatientHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pid = ref.watch(currentUserProvider).patientId!;
    final patient = ref.watch(patientProvider(pid));
    final checkIns = ref.watch(checkInsProvider(pid));
    final timeline = ref.watch(timelineProvider(pid));
    final t = Theme.of(context).textTheme;

    final greeting = AsyncBody(
      value: patient,
      builder: (p) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow(fmtDate(DateTime.now())),
          const SizedBox(height: 6),
          Text(
            'สวัสดีค่ะ ${p.displayName.split(' ').take(1).join()}',
            style: t.headlineSmall,
          ),
        ],
      ),
    );

    final status = SectionCard(
      title: 'สถานะล่าสุด',
      icon: Icons.self_improvement,
      child: AsyncBody(
        value: checkIns,
        builder: (list) => list.isEmpty
            ? Text('ยังไม่มีการเช็กอิน', style: t.bodyMedium)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    checkInLabels[list.first.status] ?? '',
                    style: t.titleLarge,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    fmtDateTime(list.first.recordedAt),
                    style: monoStyle(size: 12, color: AppColors.inkMuted),
                  ),
                  if (list.first.note != null) ...[
                    const SizedBox(height: 6),
                    Text(list.first.note!, style: t.bodyMedium),
                  ],
                ],
              ),
      ),
    );

    final next = AsyncBody(
      value: timeline,
      builder: (events) {
        final now = DateTime.now();
        final upcoming =
            events
                .where((e) => e.status == 'planned' && e.when.isAfter(now))
                .toList()
              ..sort((a, b) => a.when.compareTo(b.when));
        return SectionCard(
          title: 'นัดและการรักษาครั้งถัดไป',
          icon: Icons.event_outlined,
          trailing: TextButton(
            onPressed: () => context.go('/patient/treatment'),
            child: const Text('ดูทั้งหมด'),
          ),
          child: upcoming.isEmpty
              ? Text('ไม่มีนัดที่วางแผนไว้', style: t.bodyMedium)
              : Column(
                  children: [
                    for (var i = 0; i < upcoming.take(3).length; i++) ...[
                      if (i > 0) const Divider(height: 20),
                      Row(
                        children: [
                          SizedBox(
                            width: 64,
                            child: Text(
                              relativeDays(upcoming[i].when),
                              style: monoStyle(
                                size: 12,
                                color: AppColors.accent,
                                weight: 500,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(upcoming[i].title, style: t.titleSmall),
                          ),
                          Text(
                            fmtDate(upcoming[i].plannedAt),
                            style: monoStyle(
                              size: 12,
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
        );
      },
    );

    final actions = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          onPressed: () => context.go('/patient/symptoms/new'),
          icon: const Icon(Icons.edit_note, size: 20),
          label: const Text('รายงานอาการ'),
        ),
        OutlinedButton.icon(
          onPressed: () => context.go('/patient/guide/articles'),
          icon: const Icon(Icons.menu_book_outlined, size: 20),
          label: const Text('คู่มือดูแลตัวเอง'),
        ),
      ],
    );

    return DemoScaffold(
      title: 'หน้าหลัก',
      maxWidth: 1120,
      children: [
        greeting,
        LayoutBuilder(
          builder: (context, c) {
            final hero = _WishesHero(patientId: pid);
            if (c.maxWidth < 820) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [hero, const SizedBox(height: 14), status],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: hero),
                const SizedBox(width: 14),
                Expanded(flex: 2, child: status),
              ],
            );
          },
        ),
        LayoutBuilder(
          builder: (context, c) {
            final checkIn = CheckInCard(patientId: pid);
            if (c.maxWidth < 820) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [checkIn, const SizedBox(height: 14), next],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: checkIn),
                const SizedBox(width: 14),
                Expanded(flex: 3, child: next),
              ],
            );
          },
        ),
        actions,
      ],
    );
  }
}

/// Dark, asymmetric "My Wishes" hero — the primary entry point.
class _WishesHero extends ConsumerWidget {
  const _WishesHero({required this.patientId});

  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final steps = wishesSteps(ref, patientId);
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
                  const Eyebrow(
                    'My Wishes · ความประสงค์ของฉัน',
                    color: AppColors.heroMuted,
                  ),
                  const SizedBox(height: 14),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Text(
                      'แม้วันที่พูดไม่ได้ ความประสงค์ของคุณจะไม่หายไป',
                      style: t.headlineSmall?.copyWith(
                        color: AppColors.heroInk,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'บันทึกเมื่อพร้อม ไม่บังคับ แก้ไขได้เสมอ',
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
                          'เปิดความประสงค์ของฉัน',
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
