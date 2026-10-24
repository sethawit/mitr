import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/queries.dart';
import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/motion.dart';
import '../../data/models/account.dart';
import '../../data/models/care.dart';
import '../../data/models/funeral.dart';
import '../../data/models/vault.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../funeral/funeral_screen.dart';
import 'home_screen.dart';

final _later = DateTime(9999);

/// Home once someone's passing has been reported: what the team is doing,
/// the funeral they arranged, what they left for the viewer and support,
/// in place of the planning checklist.
class AfterLossHome extends ConsumerWidget {
  const AfterLossHome({
    super.key,
    required this.person,
    required this.view,
    required this.stage,
  });

  final CaredFor person;
  final FamilyView view;
  final PassingStage stage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final account = ref.watch(accountProvider)!;
    final verified = stage == PassingStage.verified;
    final messages = verified
        ? ref.watch(messagesForMeProvider).value ?? const <ReleasedMessage>[]
        : const <ReleasedMessage>[];
    final open = <CareTask>[
      if (verified)
        for (final task in ref.watch(tasksProvider).value ?? const [])
          if (task.status != 'done') task,
    ]..sort((a, b) => (a.dueOn ?? _later).compareTo(b.dueOn ?? _later));
    final arranged = view.temple != null || view.bodyCare != null;

    final steps = [
      (
        key: 'loss-report',
        done: true,
        icon: Icons.support_agent,
        title: tr.lossReportTitle,
        owner: null as String?,
        body: _ReportBody(view: view, stage: stage),
      ),
      (
        key: 'loss-funeral',
        done: view.confirmed,
        icon: Icons.temple_buddhist_outlined,
        title: tr.lossFuneralTitle,
        owner: arranged ? tr.ownerTeam : null,
        body: _FuneralBody(view: view),
      ),
      if (stage == PassingStage.checking || messages.isNotEmpty)
        (
          key: 'loss-messages',
          done: false,
          icon: Icons.mail_outline,
          title: tr.forYouTitle,
          owner: null,
          body: verified
              ? _MessagesBody(
                  count: messages.length,
                  first: messages.first.body,
                  from: person.shortName,
                )
              : _Note(tr.lossMessagesLater, icon: Icons.lock_outline),
        ),
      if (open.isNotEmpty)
        (
          key: 'loss-tasks',
          done: false,
          icon: Icons.checklist,
          title: tr.lossTasksTitle,
          owner: open.first.assignee == view.memberId ? tr.ownerYou : null,
          body: _Action(
            text: tr.lossTasksLeft(open.length, open.first.title),
            label: tr.lossTasksOpen,
            route: '/family/tasks',
            buttonKey: 'loss-tasks-open',
          ),
        ),
      if (stage != PassingStage.disputed)
        (
          key: 'grief-support',
          done: false,
          icon: Icons.spa_outlined,
          title: tr.griefTitle,
          owner: null,
          body: _SupportBody(view: view, from: person.shortName),
        ),
    ];
    final next = steps.indexWhere((s) => !s.done);

    return PageScaffold(
      title: tr.navHome,
      planSwitcher: true,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr.homeGreeting(account.name), style: t.headlineSmall),
            const SizedBox(height: 4),
            Text(
              tr.lossIntro,
              style: t.bodyLarge?.copyWith(color: AppColors.inkMuted),
            ),
          ],
        ),
        for (final (i, s) in steps.indexed)
          Reveal(
            index: i,
            child: _LossStep(
              key: Key(s.key),
              done: s.done,
              icon: s.icon,
              title: s.title,
              owner: s.owner,
              isNext: i == next,
              child: s.body,
            ),
          ),
      ],
    );
  }
}

/// One after-loss step: a tick once it is done, who looks after it, and
/// what there is to see or do.
class _LossStep extends StatelessWidget {
  const _LossStep({
    super.key,
    required this.done,
    required this.icon,
    required this.title,
    required this.owner,
    required this.isNext,
    required this.child,
  });

  final bool done;
  final IconData icon;
  final String title;
  final String? owner;
  final bool isNext;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isNext ? AppColors.accentSoft : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isNext ? AppColors.accent : AppColors.border,
          width: isNext ? 1.5 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: done ? AppColors.accent : AppColors.surfaceSunken,
            child: Icon(
              done ? Icons.check : icon,
              size: 20,
              color: done ? AppColors.heroInk : AppColors.accent,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (owner != null) ...[
                      const SizedBox(width: 8),
                      OwnerTag(owner!),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                child,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text, {this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: AppColors.inkMuted);
    if (icon == null) return Text(text, style: style);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.inkMuted),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}

/// A line of text and one button that opens where the rest lives.
class _Action extends StatelessWidget {
  const _Action({
    required this.text,
    required this.label,
    required this.route,
    required this.buttonKey,
  });

  final String text;
  final String label;
  final String route;
  final String buttonKey;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(text, style: Theme.of(context).textTheme.bodyMedium),
      const SizedBox(height: 10),
      OutlinedButton(
        key: Key(buttonKey),
        onPressed: () => context.go(route),
        child: Text(label),
      ),
    ],
  );
}

/// The report is in. Until the team confirms it they are checking; then
/// how far their own steps have got, and a way to say it is wrong.
class _ReportBody extends StatelessWidget {
  const _ReportBody({required this.view, required this.stage});

  final FamilyView view;
  final PassingStage stage;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    switch (stage) {
      case PassingStage.checking:
        return Column(
          key: const Key('case-reported'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              view.passingStatus == 'under_review'
                  ? tr.caseUnderReviewTitle
                  : tr.caseReportedTitle,
              style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            _Note(tr.caseReportedBody),
            const SizedBox(height: 6),
            const TeamContact(),
          ],
        );
      case PassingStage.disputed:
        return Column(
          key: const Key('case-disputed'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              tr.caseDisputedTitle,
              style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            _Note(tr.caseDisputedBody),
            const SizedBox(height: 6),
            const TeamContact(),
          ],
        );
      case PassingStage.verified:
        final steps = view.caseSteps;
        final done = steps.where((s) => s.doneAt != null).length;
        final next = steps.where((s) => s.doneAt == null).firstOrNull;
        return Column(
          key: const Key('case-steps'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr.lossTeamProgress('$done', '${steps.length}'),
              style: t.bodyMedium,
            ),
            if (next != null)
              _Note(tr.lossTeamNext(caseStepLabel(tr, next.key))),
            const DisputePassingButton(),
          ],
        );
    }
  }
}

/// The venue and body-care company the patient chose, and whether it is
/// paid. The full order opens read-only once it is confirmed.
class _FuneralBody extends StatelessWidget {
  const _FuneralBody({required this.view});

  final FamilyView view;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    if (view.temple == null && view.bodyCare == null) {
      return _Action(
        text: tr.lossFuneralNone,
        label: tr.stepStart,
        route: '/plan/funeral',
        buttonKey: 'loss-funeral-open',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final v in [?view.temple, ?view.bodyCare])
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: [
                Icon(v.kind.icon, size: 18, color: AppColors.inkMuted),
                const SizedBox(width: 8),
                Expanded(child: Text(v.name, style: t.bodyMedium)),
              ],
            ),
          ),
        _Note(
          view.paid
              ? tr.funeralPaidTitle
              : view.confirmed
              ? tr.lossFuneralUnpaid
              : tr.lossFuneralDraft,
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          key: const Key('loss-funeral-open'),
          onPressed: () => context.go('/plan/funeral'),
          child: Text(tr.lossSeeDetails),
        ),
      ],
    );
  }
}

/// The first message, then the way to read them all.
class _MessagesBody extends StatelessWidget {
  const _MessagesBody({
    required this.count,
    required this.first,
    required this.from,
  });

  final int count;
  final String first;
  final String from;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Note(tr.lossMessagesFrom(from, count)),
        const SizedBox(height: 8),
        Container(
          key: const Key('loss-message'),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.peachSoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            first,
            style: t.bodyLarge,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(
            key: const Key('loss-messages-open'),
            onPressed: () => context.go('/family/for-you'),
            child: Text(tr.lossMessagesOpen),
          ),
        ),
      ],
    );
  }
}

/// Someone to talk to: sessions the patient arranged, and asking the team.
class _SupportBody extends ConsumerWidget {
  const _SupportBody({required this.view, required this.from});

  final FamilyView view;
  final String from;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Note(tr.griefBody),
        for (final p in view.therapy) ...[
          const SizedBox(height: 8),
          Text(
            tr.lossTherapyArranged(from, p.need.recipientName, p.sessions),
            key: Key('loss-therapy-${p.id}'),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              key: const Key('grief-request'),
              onPressed: () => runMutation(
                context,
                ref,
                (r) => r.services.request(ServiceKind.grief),
                success: tr.griefSent,
              ),
              child: Text(tr.griefAsk),
            ),
            if (view.therapy.isNotEmpty)
              TextButton(
                key: const Key('loss-therapy-open'),
                onPressed: () => context.go('/family/therapy'),
                child: Text(tr.lossSeeDetails),
              ),
          ],
        ),
      ],
    );
  }
}

/// Says a verified passing is wrong. The person themselves or anyone in
/// their circle may; staff decide what happens next.
class DisputePassingButton extends ConsumerWidget {
  const DisputePassingButton({super.key, this.filled = false});

  final bool filled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final label = Text(tr.passingDispute);
    return filled
        ? FilledButton(
            key: const Key('passing-dispute'),
            onPressed: () => _dispute(context, ref),
            child: label,
          )
        : TextButton(
            key: const Key('passing-dispute'),
            onPressed: () => _dispute(context, ref),
            child: label,
          );
  }

  Future<void> _dispute(BuildContext context, WidgetRef ref) async {
    final tr = context.l10n;
    final note = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.passingDisputeTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr.passingDisputeBody),
            const SizedBox(height: 12),
            TextField(
              key: const Key('passing-dispute-note'),
              controller: note,
              minLines: 1,
              maxLines: 4,
              maxLength: 1000,
              decoration: InputDecoration(labelText: tr.passingDisputeNote),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.cancel),
          ),
          FilledButton(
            key: const Key('passing-dispute-send'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.passingDispute),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await runMutation(
      context,
      ref,
      (r) => r.services.disputePassing(note.text.trim()),
      success: tr.passingDisputeSent,
    );
  }
}

String caseStepLabel(AppLocalizations tr, String key) => switch (key) {
  'verified' => tr.stepVerified,
  'transport' => tr.stepTransport,
  'venue' => tr.stepVenue,
  'services' => tr.stepServices,
  'paperwork' => tr.stepPaperwork,
  _ => tr.stepClosed,
};

/// On someone else's plan before anything has been reported: telling the
/// team they passed away.
class ReportPassingCard extends ConsumerWidget {
  const ReportPassingCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return SectionCard(
      key: const Key('family-passing'),
      title: tr.passingTitle,
      icon: Icons.support_agent,
      color: AppColors.accentSoft,
      subtitle: tr.passingBody,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TeamContact(),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              key: const Key('passing-notify'),
              onPressed: () => _report(context, ref),
              icon: const Icon(Icons.call_outlined),
              label: Text(tr.passingNotify),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _report(BuildContext context, WidgetRef ref) async {
    final tr = context.l10n;
    var urgent = false;
    final note = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, set) => AlertDialog(
          title: Text(tr.passingConfirmTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr.passingConfirmBody),
              const SizedBox(height: 12),
              TextField(
                key: const Key('passing-note'),
                controller: note,
                minLines: 1,
                maxLines: 4,
                decoration: InputDecoration(labelText: tr.passingNote),
              ),
              SwitchListTile(
                key: const Key('passing-urgent'),
                contentPadding: EdgeInsets.zero,
                value: urgent,
                onChanged: (v) => set(() => urgent = v),
                title: Text(tr.passingUrgent),
                subtitle: Text(tr.passingUrgentBody),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(tr.cancel),
            ),
            FilledButton(
              key: const Key('passing-send'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(tr.passingNotify),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    await runMutation(
      context,
      ref,
      (r) => r.services.request(
        ServiceKind.passing,
        note: note.text.trim().isEmpty ? null : note.text.trim(),
        urgent: urgent,
      ),
      success: tr.passingSent,
    );
  }
}
