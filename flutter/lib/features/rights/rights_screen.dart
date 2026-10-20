import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/widgets/common.dart';
import '../../core/widgets/motion.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../hub/hubs.dart';

/// Healthcare rights in short: which scheme covers you, the Gold Card,
/// palliative care under it, and what people aged 60 or over can claim.
/// The longer versions are Ask Mitr articles.
class RightsScreen extends StatelessWidget {
  const RightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;

    Future<void> call(String number) async {
      final ok = await launchUrl(Uri.parse('tel:$number'));
      if (!ok && context.mounted) {
        showMessage(ScaffoldMessenger.of(context), tr.openLinkFailed(number));
      }
    }

    Widget points(List<String> items) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final p in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 3),
                  child: Icon(Icons.check, size: 18, color: AppColors.accent),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(p, style: t.bodyMedium)),
              ],
            ),
          ),
      ],
    );

    final topics = [
      (
        'uc',
        Icons.credit_card_outlined,
        tr.rightsUcTitle,
        points([tr.rightsUc1, tr.rightsUc2, tr.rightsUc3]),
      ),
      (
        'palliative',
        Icons.home_outlined,
        tr.rightsPalliativeTitle,
        points([tr.rightsPal1, tr.rightsPal2, tr.rightsPal3]),
      ),
      (
        'allowance',
        Icons.payments_outlined,
        tr.rightsAllowanceTitle,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _AllowanceLadder(),
            const SizedBox(height: 10),
            points([tr.rightsAllowanceHow]),
          ],
        ),
      ),
      (
        'elder',
        Icons.elderly_outlined,
        tr.rightsElderTitle,
        points([tr.rightsElder1, tr.rightsElder2, tr.rightsElder3]),
      ),
    ];

    return PageScaffold(
      title: tr.rightsTitle,
      children: [
        Reveal(
          child: Column(
            key: const Key('rights-check'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(tr.rightsCheckTitle, style: t.titleLarge),
              const SizedBox(height: 4),
              Text(
                tr.rightsCheckBody,
                style: t.bodyMedium?.copyWith(color: AppColors.inkMuted),
              ),
              const SizedBox(height: 14),
              // The scheme most people hold gets the big tile.
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _Hotline(
                        number: '1330',
                        label: tr.rightsNhso,
                        primary: true,
                        onTap: () => call('1330'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Hotline(
                            number: '1506',
                            label: tr.rightsSso,
                            onTap: () => call('1506'),
                          ),
                          const SizedBox(height: 10),
                          _Hotline(
                            number: '1300',
                            label: tr.rightsSocial,
                            onTap: () => call('1300'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Reveal(
          index: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Column(
                children: [
                  for (final (i, (key, icon, title, body))
                      in topics.indexed) ...[
                    if (i > 0)
                      const Divider(
                        height: 1,
                        indent: 56,
                        color: AppColors.border,
                      ),
                    Material(
                      color: Colors.transparent,
                      child: ExpansionTile(
                        key: Key('rights-$key'),
                        leading: Icon(icon, color: AppColors.accent),
                        title: Text(title, style: t.titleMedium),
                        shape: const Border(),
                        collapsedShape: const Border(),
                        childrenPadding: const EdgeInsets.fromLTRB(
                          56,
                          0,
                          16,
                          12,
                        ),
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        children: [body],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        Reveal(index: 2, child: InfoBanner(tr.rightsCheckNote)),
        Reveal(
          index: 3,
          child: LinkTile(
            key: const Key('rights-ask'),
            icon: Icons.chat_bubble_outline,
            title: tr.rightsAsk,
            onTap: () => context.go('/assistant'),
          ),
        ),
      ],
    );
  }
}

/// A hotline as a tile: the number large in mono, who answers below.
class _Hotline extends StatelessWidget {
  const _Hotline({
    required this.number,
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  final String number;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final ink = primary ? AppColors.heroInk : AppColors.ink;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: primary ? AppColors.hero : AppColors.accentSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Pressable(
        key: Key('call-$number'),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(primary ? 18 : 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                Icons.call_outlined,
                size: primary ? 22 : 18,
                color: primary ? AppColors.peach : AppColors.accent,
              ),
              SizedBox(height: primary ? 28 : 10),
              Text(
                number,
                style: monoStyle(
                  size: primary ? 34 : 20,
                  weight: 500,
                  color: ink,
                ),
              ),
              Text(
                label,
                style: t.bodySmall?.copyWith(
                  color: primary ? AppColors.heroMuted : AppColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The monthly allowance as bars that grow with age, so the step up reads
/// at a glance. The bars grow in when the section opens.
class _AllowanceLadder extends StatelessWidget {
  const _AllowanceLadder();

  static const _steps = [
    ('60–69', 600),
    ('70–79', 700),
    ('80–89', 800),
    ('90+', 1000),
  ];

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final still = reduceMotion(context);
    return Column(
      children: [
        for (final (i, (ages, baht)) in _steps.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 92,
                  child: Text(tr.rightsAge(ages), style: t.bodySmall),
                ),
                Expanded(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: still ? 1 : 0, end: 1),
                    duration: Duration(milliseconds: 500 + i * 90),
                    curve: motionCurve,
                    builder: (context, v, _) => FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: v * baht / 1000,
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: Color.lerp(
                            AppColors.accentSoft,
                            AppColors.accent,
                            i / (_steps.length - 1),
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(tr.rightsPerMonth(baht), style: monoStyle(size: 12)),
              ],
            ),
          ),
      ],
    );
  }
}
