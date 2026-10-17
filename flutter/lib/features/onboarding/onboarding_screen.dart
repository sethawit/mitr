import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/demo/red_flag_rules.dart';
import '../../core/widgets/common.dart';
import '../../theme/app_theme.dart';

class _Panel {
  const _Panel(this.icon, this.eyebrow, this.title, this.body, this.points);
  final IconData icon;
  final String eyebrow;
  final String title;
  final String body;
  final List<String> points;
}

const _panels = [
  _Panel(
    Icons.favorite_outline,
    'สิ่งที่แอปช่วยได้',
    'แม้วันที่พูดไม่ได้\nความประสงค์ของคุณจะไม่หายไป',
    'บันทึกสิ่งที่สำคัญกับคุณ ให้ครอบครัวและทีมรักษาเข้าใจ — ทำเมื่อพร้อม แก้ไขได้เสมอ',
    [
      'สิ่งที่สำคัญกับฉัน และ Living Will',
      'ความประสงค์งานศพ',
      'รายงานอาการ และไทม์ไลน์การรักษา',
    ],
  ),
  _Panel(
    Icons.health_and_safety_outlined,
    'คำแนะนำ ไม่ใช่ห้องฉุกเฉิน',
    'ข้อมูลในแอปคือความรู้\nไม่ใช่การวินิจฉัย',
    monitoringDisclaimer,
    ['ฉุกเฉินโทร 1669', 'ไข้ ≥ 38°C ระหว่างเคมีบำบัด: ติดต่อทีมรักษาทันที'],
  ),
  _Panel(
    Icons.lock_outline,
    'ความเป็นส่วนตัว',
    'คุณเลือกเองว่า\nใครเห็นอะไร',
    'แบ่งปันทีละหมวด ถอนสิทธิ์ได้ทุกเมื่อ ผู้ดูแลไม่ได้รับสิทธิ์โดยอัตโนมัติ',
    [
      'ต้นแบบนี้ใช้ข้อมูลสมมติ (DEMO) เท่านั้น',
      'กรุณาอย่ากรอกข้อมูลสุขภาพหรือเอกสารจริง',
    ],
  ),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  void _finish() {
    ref.read(sessionProvider.notifier).completeOnboarding();
    final user = ref.read(sessionProvider).user;
    context.go(user == null ? '/role-select' : homeRouteFor(user.role));
  }

  void _next() => _controller.nextPage(
    duration: Duration(milliseconds: reduceMotion(context) ? 1 : 420),
    curve: motionCurve,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = _page == _panels.length - 1;
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final t = Theme.of(context).textTheme;

    final pager = PageView(
      controller: _controller,
      onPageChanged: (i) => setState(() => _page = i),
      children: [
        for (var i = 0; i < _panels.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: wide
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                if (!wide) const SizedBox(height: 24),
                IconTile(
                  _panels[i].icon,
                  size: 52,
                  color: AppColors.accent,
                  background: AppColors.accentSoft,
                ),
                const SizedBox(height: 28),
                Eyebrow(
                  '${i + 1} / ${_panels.length}  ·  ${_panels[i].eyebrow}',
                ),
                const SizedBox(height: 10),
                Text(_panels[i].title, style: t.headlineMedium),
                const SizedBox(height: 14),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Text(
                    _panels[i].body,
                    style: t.bodyLarge?.copyWith(color: AppColors.inkMuted),
                  ),
                ),
                const SizedBox(height: 22),
                for (final p in _panels[i].points)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 3),
                          child: Icon(
                            Icons.check,
                            size: 18,
                            color: AppColors.accent,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(p, style: t.bodyMedium)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );

    final controls = Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      child: Row(
        children: [
          for (var i = 0; i < _panels.length; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 320),
              curve: motionCurve,
              margin: const EdgeInsets.only(right: 6),
              width: i == _page ? 28 : 10,
              height: 4,
              decoration: BoxDecoration(
                color: i <= _page ? AppColors.ink : AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                TextButton(onPressed: _finish, child: const Text('ข้าม')),
                FilledButton(
                  key: const Key('onboarding-next'),
                  onPressed: last ? _finish : _next,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(last ? 'เริ่มใช้งาน' : 'ถัดไป'),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: wide
            ? Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Column(
                      children: [
                        Expanded(child: pager),
                        controls,
                      ],
                    ),
                  ),
                  Expanded(flex: 4, child: _HeroPreview(page: _page)),
                ],
              )
            : Column(
                children: [
                  Expanded(child: pager),
                  controls,
                ],
              ),
      ),
    );
  }
}

/// Right-hand visual on wide screens: a quiet preview of what the patient
/// builds, changing with the current panel.
class _HeroPreview extends StatelessWidget {
  const _HeroPreview({required this.page});

  final int page;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final rows = [
      (
        'สิ่งที่สำคัญกับฉัน',
        'ยืนยันแล้ว • ฉบับที่ 2',
        Icons.chat_bubble_outline,
      ),
      ('Living Will', 'พร้อมปรึกษาแพทย์', Icons.description_outlined),
      ('ความประสงค์งานศพ', 'ฉบับร่าง', Icons.local_florist_outlined),
      ('แบ่งปันกับลูกชาย', '2 หมวด', Icons.people_alt_outlined),
    ];
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: AppColors.hero,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Eyebrow('ตัวอย่าง (DEMO)', color: AppColors.heroMuted),
          const SizedBox(height: 12),
          Text(
            'ความประสงค์ของฉัน',
            style: t.headlineSmall?.copyWith(color: AppColors.heroInk),
          ),
          const SizedBox(height: 28),
          for (var i = 0; i < rows.length; i++)
            AnimatedOpacity(
              duration: const Duration(milliseconds: 400),
              curve: motionCurve,
              opacity: page == 0 || i == page ? 1 : 0.35,
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E2B27),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0x14FFFFFF)),
                ),
                child: Row(
                  children: [
                    Icon(rows[i].$3, size: 20, color: AppColors.heroMuted),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        rows[i].$1,
                        style: t.titleSmall?.copyWith(color: AppColors.heroInk),
                      ),
                    ),
                    Text(
                      rows[i].$2,
                      style: t.bodySmall?.copyWith(color: AppColors.heroMuted),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
