import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/account.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// Invite family members. Each gets a code to sign up with; once joined they
/// see only the funeral location and the company caring for the body.
class FamilyScreen extends ConsumerWidget {
  const FamilyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return PageScaffold(
      title: tr.familiesTitle,
      children: [
        Text(
          tr.familyIntro,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            key: const Key('family-add'),
            onPressed: () => _add(context, ref),
            icon: const Icon(Icons.person_add_alt),
            label: Text(tr.familyAdd),
          ),
        ),
        AsyncBody(
          value: ref.watch(membersProvider),
          builder: (members) => members.isEmpty
              ? EmptyState(tr.familyEmpty, icon: Icons.family_restroom)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final m in members) ...[
                      _MemberCard(member: m),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final tr = context.l10n;
    final name = TextEditingController();
    final relation = TextEditingController();
    final form = GlobalKey<FormState>();
    String? req(String? v) =>
        (v?.trim().isEmpty ?? true) ? tr.errRequired : null;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.familyAdd),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('family-name'),
                controller: name,
                decoration: InputDecoration(labelText: tr.fieldName),
                validator: req,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('family-relation'),
                controller: relation,
                decoration: InputDecoration(
                  labelText: tr.fieldRelation,
                  hintText: tr.fieldRelationHint,
                ),
                validator: req,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.cancel),
          ),
          FilledButton(
            key: const Key('family-invite'),
            onPressed: () {
              if (form.currentState!.validate()) Navigator.pop(context, true);
            },
            child: Text(tr.familyInvite),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final m = await runMutation(
      context,
      ref,
      (r) => r.family.invite(name.text, relation.text),
    );
    if (m == null || !context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.familyCodeTitle(m.name)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectableText(
              m.code,
              key: const Key('family-new-code'),
              style: monoStyle(size: 24, weight: 500),
            ),
            const SizedBox(height: 10),
            Text(tr.familyCodeBody),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr.understood),
          ),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.member});

  final FamilyMember member;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    return SectionCard(
      key: Key('member-${member.id}'),
      title: member.name,
      subtitle: member.relation,
      icon: Icons.person_outline,
      trailing: StatusChip(
        member.joined ? tr.familyJoined : tr.familyPending,
        color: member.joined ? AppColors.accent : AppColors.peachDeep,
      ),
      child: member.joined
          ? Text(
              tr.familyJoinedBody,
              style: Theme.of(context).textTheme.bodySmall,
            )
          : Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text(
                  tr.inviteCodeLabel,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                SelectableText(
                  member.code,
                  style: monoStyle(size: 15, weight: 500),
                ),
                IconButton(
                  tooltip: tr.copy,
                  icon: const Icon(Icons.copy, size: 18),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: member.code));
                    showMessage(ScaffoldMessenger.of(context), tr.copied);
                  },
                ),
              ],
            ),
    );
  }
}
