import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/widgets/common.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// Three cards, one per feature, shown on first open and from Settings.
class GuideScreen extends ConsumerStatefulWidget {
  const GuideScreen({super.key});

  @override
  ConsumerState<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends ConsumerState<GuideScreen> {
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _finish() {
    ref.read(guideSeenProvider.notifier).markSeen();
    context.go('/');
  }

  void _next() {
    if (_index == 2) return _finish();
    _pages.nextPage(
      duration: Duration(milliseconds: reduceMotion(context) ? 1 : 320),
      curve: motionCurve,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final cards = [
      (Icons.favorite_border, tr.guide1Title, tr.guide1Body),
      (Icons.local_florist_outlined, tr.guide2Title, tr.guide2Body),
      (Icons.family_restroom, tr.guide3Title, tr.guide3Body),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(tr.guideOpen),
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            key: const Key('guide-skip'),
            onPressed: _finish,
            child: Text(tr.guideSkip),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (i) => setState(() => _index = i),
                children: [
                  for (final (i, (icon, title, body)) in cards.indexed)
                    _GuideCard(
                      step: i + 1,
                      icon: icon,
                      title: title,
                      body: body,
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Row(
                children: [
                  for (var i = 0; i < cards.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      curve: motionCurve,
                      margin: const EdgeInsets.only(right: 6),
                      width: i == _index ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _index
                            ? AppColors.accent
                            : AppColors.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  const Spacer(),
                  FilledButton(
                    key: const Key('guide-next'),
                    onPressed: _next,
                    child: Text(_index == 2 ? tr.guideDone : tr.next),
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

class _GuideCard extends StatelessWidget {
  const _GuideCard({
    required this.step,
    required this.icon,
    required this.title,
    required this.body,
  });

  final int step;
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon, size: 72),
          const SizedBox(height: 28),
          Eyebrow(context.l10n.guideStep('$step')),
          const SizedBox(height: 8),
          Text(title, style: t.headlineMedium),
          const SizedBox(height: 12),
          Text(
            body,
            style: t.bodyLarge?.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }
}
