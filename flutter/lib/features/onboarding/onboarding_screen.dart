import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/widgets/common.dart';
import '../../theme/app_theme.dart';
import '../../l10n/l10n.dart';

class _Panel {
  const _Panel(this.icon, this.eyebrow, this.title, this.body, this.points);
  final IconData icon;
  final String eyebrow;
  final String title;
  final String body;
  final List<String> points;
}

List<_Panel> _panelsFor(AppLocalizations tr) => [
  _Panel(Icons.favorite_outline, tr.onb1Eyebrow, tr.onb1Title, tr.onb1Body, [
    tr.onb1Point1,
    tr.onb1Point2,
    tr.onb1Point3,
  ]),
  _Panel(
    Icons.health_and_safety_outlined,
    tr.onb2Eyebrow,
    tr.onb2Title,
    tr.monitoringDisclaimer,
    [tr.onb2Point1, tr.onb2Point2],
  ),
  _Panel(Icons.lock_outline, tr.onb3Eyebrow, tr.onb3Title, tr.onb3Body, [
    tr.onb3Point1,
    tr.onb3Point2,
  ]),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  AppLocalizations get tr => context.l10n;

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
    final tr = context.l10n;
    final panels = _panelsFor(tr);
    final last = _page == panels.length - 1;
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final t = Theme.of(context).textTheme;

    final pager = PageView(
      controller: _controller,
      onPageChanged: (i) => setState(() => _page = i),
      children: [
        for (var i = 0; i < panels.length; i++)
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
                  panels[i].icon,
                  size: 52,
                  color: AppColors.accent,
                  background: AppColors.accentSoft,
                ),
                const SizedBox(height: 28),
                Eyebrow('${i + 1} / ${panels.length}  ·  ${panels[i].eyebrow}'),
                const SizedBox(height: 10),
                Text(panels[i].title, style: t.headlineMedium),
                const SizedBox(height: 14),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Text(
                    panels[i].body,
                    style: t.bodyLarge?.copyWith(color: AppColors.inkMuted),
                  ),
                ),
                const SizedBox(height: 22),
                for (final p in panels[i].points)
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
          for (var i = 0; i < panels.length; i++)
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
                TextButton(onPressed: _finish, child: Text(tr.skip)),
                FilledButton(
                  key: const Key('onboarding-next'),
                  onPressed: last ? _finish : _next,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(last ? tr.getStarted : tr.next),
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
        child: Stack(
          children: [
            Positioned.fill(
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
            const Positioned(top: 12, right: 16, child: LanguageSwitch()),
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
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final rows = [
      (
        tr.stepValues,
        '${tr.statusConfirmed} • ${tr.versionN('2')}',
        Icons.chat_bubble_outline,
      ),
      ('Living Will', tr.previewReady, Icons.description_outlined),
      (tr.scopeFuneralWishes, tr.statusDraft, Icons.local_florist_outlined),
      (
        tr.previewSharedWithSon,
        tr.previewTwoCategories,
        Icons.people_alt_outlined,
      ),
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
          Eyebrow(tr.previewEyebrow, color: AppColors.heroMuted),
          const SizedBox(height: 12),
          Text(
            tr.myWishesTitle,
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
