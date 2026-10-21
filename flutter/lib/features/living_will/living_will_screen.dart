import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// What a Living Will is, the official Thai e-Living Will service, and what
/// to tell the person responsible afterwards.
class LivingWillScreen extends ConsumerWidget {
  const LivingWillScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final url = ref.watch(configProvider).livingWillUrl;
    final done = ref.watch(planProvider).value?.isDone('living_will') ?? false;
    final state = ref.watch(livingWillProvider).value;

    Future<void> open() async {
      final ok = await ref.read(linkOpenerProvider)(Uri.parse(url));
      if (!ok) {
        if (context.mounted) {
          showMessage(ScaffoldMessenger.of(context), tr.openLinkFailed(url));
        }
        return;
      }
      if (context.mounted) {
        await runMutation(context, ref, (r) => r.plan.openedLivingWill());
      }
    }

    return PageScaffold(
      title: tr.livingWillTitle,
      children: [
        SectionCard(
          title: tr.lwWhatTitle,
          icon: Icons.description_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr.lwWhatBody, style: t.bodyMedium),
              const SizedBox(height: 12),
              for (final p in [
                tr.lwPoint1,
                tr.lwPoint2,
                tr.lwPoint3,
                tr.lwPoint4,
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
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
        InfoBanner(tr.lwNotLastWill),
        InfoBanner(tr.lwNotAdvice),
        if (state != null)
          SectionCard(
            key: const Key('lw-status'),
            title: tr.lwStatusTitle,
            icon: Icons.flag_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(switch (state.status) {
                  'user_reported_complete' => tr.lwReported,
                  'opened_official_site' => tr.lwOpenedOn(
                    fmtDate(state.openedAt),
                  ),
                  _ => tr.lwNotStarted,
                }, style: t.bodyMedium),
                if (state.status == 'user_reported_complete') ...[
                  const SizedBox(height: 8),
                  Text(tr.lwTellSomeone, style: t.bodyMedium),
                ],
              ],
            ),
          ),
        SectionCard(
          title: tr.lwMakeTitle,
          icon: Icons.open_in_new,
          color: AppColors.accentSoft,
          subtitle: tr.lwMakeBody,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  key: const Key('lw-open'),
                  onPressed: open,
                  icon: const Icon(Icons.open_in_new),
                  label: Text(tr.lwOpen),
                ),
              ),
              const SizedBox(height: 6),
              Text(url, style: monoStyle(size: 12, color: AppColors.inkMuted)),
            ],
          ),
        ),
        SectionCard(
          key: const Key('lw-tell'),
          title: tr.lwTellTitle,
          icon: Icons.record_voice_over_outlined,
          subtitle: tr.lwTellBody,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final s in [
                tr.lwTellFuneral,
                tr.lwTellWill,
                tr.lwTellOrganize,
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text('•  $s', style: t.bodyMedium),
                ),
              const SizedBox(height: 8),
              const TeamContact(),
            ],
          ),
        ),
        CheckboxListTile(
          key: const Key('lw-done'),
          value: done,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(tr.lwMarkDone),
          subtitle: Text(tr.lwMarkDoneNote),
          onChanged: (v) => runMutation(
            context,
            ref,
            (r) => r.plan.setItemDone('living_will', v ?? false),
          ),
        ),
      ],
    );
  }
}
