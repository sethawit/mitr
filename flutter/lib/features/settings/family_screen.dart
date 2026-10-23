import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/queries.dart';
import '../../core/format.dart';
import '../../core/widgets/common.dart';
import '../../data/models/account.dart';
import '../../data/models/care.dart';
import '../documents/documents_screen.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// Invite family members, name one coordinator, and decide what each person
/// sees. Each gets a code to sign up with.
class FamilyScreen extends ConsumerWidget {
  const FamilyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return PageScaffold(
      title: tr.familiesTitle,
      children: [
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
          value: ref.watch(myMembersProvider),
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
    var coordinator = false;
    String? req(String? v) =>
        (v?.trim().isEmpty ?? true) ? tr.errRequired : null;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, set) => AlertDialog(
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
                SwitchListTile(
                  key: const Key('family-coordinator'),
                  contentPadding: EdgeInsets.zero,
                  value: coordinator,
                  onChanged: (v) => set(() => coordinator = v),
                  title: Text(tr.coordinatorRole),
                  subtitle: Text(tr.coordinatorRoleBody),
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
      ),
    );
    if (ok != true || !context.mounted) return;
    final m = await runMutation(
      context,
      ref,
      (r) => r.family.invite(
        name.text,
        relation.text,
        role: coordinator ? 'coordinator' : 'member',
      ),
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

class _MemberCard extends ConsumerWidget {
  const _MemberCard({required this.member});

  final FamilyMember member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    return SectionCard(
      key: Key('member-${member.id}'),
      title: member.name,
      subtitle: member.isCoordinator
          ? '${member.relation} · ${tr.coordinatorRole}'
          : member.relation,
      icon: member.isCoordinator ? Icons.star_outline : Icons.person_outline,
      trailing: StatusChip(
        member.joined ? tr.familyJoined : tr.familyPending,
        color: member.joined ? AppColors.accent : AppColors.peachDeep,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            member.isCoordinator
                ? tr.accessEverything
                : member.permissions.isEmpty
                ? tr.accessNothing
                : tr.accessSome(
                    shareCategories
                        .where(member.permissions.contains)
                        .map((c) => shareCategoryLabel(tr, c))
                        .join(', '),
                  ),
            style: t.bodySmall,
          ),
          if (member.joined)
            Text(
              member.sharesWithMe.isEmpty
                  ? tr.sharesBackNothing
                  : tr.sharesBackSome(
                      shareCategories
                          .where(member.sharesWithMe.contains)
                          .map((c) => shareCategoryLabel(tr, c))
                          .join(', '),
                    ),
              style: t.bodySmall?.copyWith(color: AppColors.inkMuted),
            ),
          if (!member.joined)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text(tr.inviteCodeLabel, style: t.bodySmall),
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
                if (member.codeExpiresAt case final until?)
                  Text(
                    until.isBefore(DateTime.now())
                        ? tr.inviteExpired
                        : tr.inviteExpires(fmtDate(until)),
                    style: t.bodySmall?.copyWith(color: AppColors.inkMuted),
                  ),
                TextButton(
                  key: Key('member-new-code-${member.id}'),
                  onPressed: () => runMutation(
                    context,
                    ref,
                    (r) => r.family.newInviteCode(member.id),
                    success: tr.inviteNewCodeDone,
                  ),
                  child: Text(tr.inviteNewCode),
                ),
                TextButton(
                  key: Key('member-revoke-${member.id}'),
                  onPressed: () => runMutation(
                    context,
                    ref,
                    (r) => r.family.revokeInvite(member.id),
                    success: tr.inviteRevoked,
                  ),
                  child: Text(tr.inviteRevoke),
                ),
              ],
            ),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            key: Key('member-access-${member.id}'),
            onPressed: () => _editAccess(context, ref),
            icon: const Icon(Icons.tune, size: 18),
            label: Text(tr.accessEdit),
          ),
        ],
      ),
    );
  }

  Future<void> _editAccess(BuildContext context, WidgetRef ref) async {
    final tr = context.l10n;
    var coordinator = member.isCoordinator;
    final picked = {...member.permissions};
    final ok = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, set) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                tr.accessTitle(member.name),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SwitchListTile(
                key: const Key('access-coordinator'),
                contentPadding: EdgeInsets.zero,
                value: coordinator,
                onChanged: (v) => set(() => coordinator = v),
                title: Text(tr.coordinatorRole),
                subtitle: Text(tr.coordinatorRoleBody),
              ),
              if (!coordinator) ...[
                const SizedBox(height: 8),
                Text(
                  tr.accessPick,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in shareCategories)
                      FilterChip(
                        key: Key('access-$c'),
                        label: Text(shareCategoryLabel(tr, c)),
                        selected: picked.contains(c),
                        onSelected: (v) =>
                            set(() => v ? picked.add(c) : picked.remove(c)),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  key: const Key('access-save'),
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(tr.save),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    await runMutation(
      context,
      ref,
      (r) => r.family.updateMember(
        member.id,
        role: coordinator ? 'coordinator' : 'member',
        permissions: picked,
      ),
      success: tr.saved,
    );
  }
}
