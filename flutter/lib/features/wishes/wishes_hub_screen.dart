import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/motion.dart';
import '../../data/mock/seed.dart';
import '../../data/models/people.dart';
import '../../theme/app_theme.dart';
import 'wishes_progress.dart';
import '../../l10n/l10n.dart';

class WishesHubScreen extends ConsumerWidget {
  const WishesHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final pid = ref.watch(currentUserProvider).patientId!;
    final wish = ref.watch(wishProvider(pid));
    final lw = ref.watch(livingWillProvider(pid));
    final funeral = ref.watch(funeralProvider(pid));
    final access = ref.watch(accessProvider(pid));
    final steps = wishesSteps(ref, pid, tr);
    final t = Theme.of(context).textTheme;
    void go(String path) => context.go('/patient/wishes/$path');

    final values = _Tile(
      tileKey: 'values',
      tall: true,
      tinted: true,
      icon: Icons.chat_bubble_outline,
      eyebrow: tr.wishesStartHere,
      title: tr.stepValues,
      body: tr.wishesValuesBody,
      status: AsyncBody(
        value: wish,
        builder: (w) => StatusChip(
          w == null
              ? tr.statusNotStarted
              : '${w.isConfirmed ? tr.statusConfirmed : tr.statusDraft} · v${w.version} · ${fmtDate(w.updatedAt)}',
          color: w?.isConfirmed ?? false
              ? AppColors.accent
              : AppColors.inkMuted,
        ),
      ),
      onTap: () => go('values'),
    );
    final livingWill = _Tile(
      tileKey: 'living-will',
      icon: Icons.description_outlined,
      title: 'Living Will',
      body: tr.wishesLivingWillBody,
      status: AsyncBody(
        value: lw,
        builder: (l) => StatusChip(l.status.label(tr)),
      ),
      onTap: () => go('living-will'),
    );
    final funeralTile = _Tile(
      tileKey: 'funeral',
      icon: Icons.local_florist_outlined,
      title: tr.scopeFuneralWishes,
      body: tr.wishesFuneralBody,
      status: AsyncBody(
        value: funeral,
        builder: (f) => StatusChip(
          f.isEmpty
              ? tr.statusNotStarted
              : (f.status == 'confirmed' ? tr.statusConfirmed : tr.statusDraft),
          color: f.status == 'confirmed' ? AppColors.accent : null,
        ),
      ),
      onTap: () => go('funeral'),
    );

    final sharing = Card(
      child: Pressable(
        key: const Key('wishes-contacts'),
        onTap: () => go('contacts'),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              const IconTile(Icons.people_alt_outlined),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr.contactsTitleLong, style: t.titleSmall),
                    const SizedBox(height: 2),
                    Text(tr.contactsSubtitle, style: t.bodySmall),
                  ],
                ),
              ),
              AsyncBody(
                value: access,
                builder: (list) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final g in list.take(4))
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: _Initial(grant: g),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: AppColors.inkMuted),
            ],
          ),
        ),
      ),
    );

    final records = Card(
      child: Column(
        children: [
          _RecordRow(
            'documents',
            Icons.folder_outlined,
            tr.documentsTitle,
            tr.documentsSubtitle,
            () => go('documents'),
          ),
          const Divider(indent: 18, endIndent: 18),
          _RecordRow(
            'insurance',
            Icons.shield_outlined,
            tr.scopeInsurance,
            tr.insuranceSubtitle,
            () => go('insurance'),
          ),
          const Divider(indent: 18, endIndent: 18),
          _RecordRow(
            'last-will',
            Icons.gavel_outlined,
            tr.scopeLastWill,
            tr.lastWillSubtitle,
            () => go('last-will'),
          ),
        ],
      ),
    );

    return DemoScaffold(
      title: tr.myWishesTitle,
      maxWidth: 1040,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Eyebrow('My Wishes'),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Text(tr.promise, style: t.headlineSmall),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Text(
                tr.wishesHubBody,
                style: t.bodyMedium?.copyWith(color: AppColors.inkMuted),
              ),
            ),
            if (steps != null) ...[
              const SizedBox(height: 18),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: WishesProgressBar(steps: steps),
              ),
            ],
          ],
        ),
        LayoutBuilder(
          builder: (context, c) {
            if (c.maxWidth < 760) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  values,
                  const SizedBox(height: 12),
                  livingWill,
                  const SizedBox(height: 12),
                  funeralTile,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: values),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      livingWill,
                      const SizedBox(height: 12),
                      funeralTile,
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        sharing,
        Padding(
          padding: EdgeInsets.only(top: 8),
          child: Eyebrow(tr.familyRecordsEyebrow),
        ),
        records,
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.tileKey,
    required this.icon,
    required this.title,
    required this.body,
    required this.status,
    required this.onTap,
    this.eyebrow,
    this.tall = false,
    this.tinted = false,
  });

  final String tileKey;
  final IconData icon;
  final String? eyebrow;
  final String title;
  final String body;
  final Widget status;
  final VoidCallback onTap;
  final bool tall;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: tinted ? AppColors.accentSoft : AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: tinted ? null : Border.all(color: AppColors.border),
      ),
      child: Pressable(
        key: Key('wishes-$tileKey'),
        borderRadius: 24,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(tall ? 24 : 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  IconTile(
                    icon,
                    size: tall ? 44 : 36,
                    color: tinted ? AppColors.accent : AppColors.ink,
                    background: tinted
                        ? AppColors.surface
                        : AppColors.surfaceSunken,
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.arrow_outward,
                    size: 18,
                    color: AppColors.inkMuted,
                  ),
                ],
              ),
              SizedBox(height: tall ? 36 : 16),
              if (eyebrow != null) ...[
                Eyebrow(eyebrow!, color: AppColors.accent),
                const SizedBox(height: 6),
              ],
              Text(title, style: tall ? t.headlineSmall : t.titleMedium),
              const SizedBox(height: 6),
              Text(body, style: t.bodySmall),
              const SizedBox(height: 14),
              status,
            ],
          ),
        ),
      ),
    );
  }
}

class _RecordRow extends StatelessWidget {
  const _RecordRow(
    this.keyName,
    this.icon,
    this.title,
    this.subtitle,
    this.onTap,
  );

  final String keyName;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Pressable(
      key: Key('wishes-$keyName'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            IconTile(icon, size: 32),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.titleSmall),
                  Text(subtitle, style: t.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.inkMuted),
          ],
        ),
      ),
    );
  }
}

/// Contact initial; filled when anything is shared with them.
class _Initial extends StatelessWidget {
  const _Initial({required this.grant});

  final AccessGrant grant;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final shared = grant.scopes.isNotEmpty;
    final name = grant.contactName.replaceFirst(thaiHonorific, '');
    return Tooltip(
      message:
          '${grant.contactName}: ${shared ? tr.sharedNCategories('${grant.scopes.length}') : tr.accessNotShared}',
      child: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: shared ? AppColors.accent : AppColors.surface,
          border: Border.all(
            color: shared ? AppColors.accent : AppColors.border,
          ),
        ),
        child: grant.isCareTeam
            ? Icon(
                Icons.medical_services_outlined,
                size: 14,
                color: shared ? Colors.white : AppColors.inkMuted,
              )
            : Text(
                name.isEmpty ? '?' : name.characters.first,
                style: typeStyle(
                  13,
                  600,
                  color: shared ? Colors.white : AppColors.inkMuted,
                ),
              ),
      ),
    );
  }
}
