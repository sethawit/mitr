import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/common.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// Before any question: planning ahead is the patient's own choice, and
/// says nothing about how much time they have.
class RespectScreen extends StatelessWidget {
  const RespectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    return DemoScaffold(
      title: tr.brandName,
      showLanguage: true,
      children: [
        IconTile(
          Icons.spa_outlined,
          size: 52,
          color: AppColors.demo,
          background: AppColors.peachSoft,
        ),
        Text(tr.respectTitle, style: t.headlineMedium),
        Text(
          tr.respectBody,
          style: t.bodyLarge?.copyWith(color: AppColors.inkMuted),
        ),
        for (final p in [tr.respectPoint1, tr.respectPoint2, tr.respectPoint3])
          Row(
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
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(
              key: const Key('respect-continue'),
              onPressed: () => context.go('/questions'),
              child: Text(tr.respectContinue),
            ),
            TextButton(
              onPressed: () => context.go('/welcome'),
              child: Text(tr.back),
            ),
          ],
        ),
      ],
    );
  }
}
