import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/queries.dart';
import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../data/models/account.dart';
import '../../data/models/care.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// Who may reword, reassign and delete: the circle's owner or its
/// coordinator. Everyone with access may tick tasks off and take one on.
/// Like the server, this follows the circle open, not the account's role.
final _managesProvider = Provider<bool>((ref) {
  if (ref.watch(accountProvider) == null) return false;
  if (ref.watch(subjectProvider) == null) return true;
  return ref.watch(familyViewProvider).value?.isCoordinator ?? false;
});

/// The viewer's member id in the circle open; null in their own circle.
final _myMemberIdProvider = Provider<String?>((ref) {
  if (ref.watch(subjectProvider) == null) return null;
  return ref.watch(familyViewProvider).value?.memberId;
});

/// The family's shared work: the after-loss checklist and anything added.
class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

enum _Filter { open, mine, done }

class _TasksScreenState extends ConsumerState<TasksScreen> {
  _Filter _filter = _Filter.open;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final manages = ref.watch(_managesProvider);
    final me = ref.watch(_myMemberIdProvider);
    final members = ref.watch(membersProvider).value ?? const <FamilyMember>[];
    final names = {for (final m in members) m.id: m.name};
    // In someone else's circle, "patient" is them, not you.
    final owner = ref.watch(subjectProvider) == null
        ? tr.taskPatient
        : ref.watch(familyViewProvider).value?.patientName ?? tr.taskPatient;

    return PageScaffold(
      title: tr.tasksTitle,
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('task-add'),
        onPressed: () => _editTask(context, ref, members),
        icon: const Icon(Icons.add),
        label: Text(tr.taskAdd),
      ),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in _Filter.values)
              if (f != _Filter.mine ||
                  me != null ||
                  ref.watch(subjectProvider) == null)
                ChoiceChip(
                  key: Key('tasks-${f.name}'),
                  label: Text(switch (f) {
                    _Filter.open => tr.tasksOpen,
                    _Filter.mine => tr.tasksMine,
                    _Filter.done => tr.tasksDone,
                  }),
                  selected: _filter == f,
                  onSelected: (_) => setState(() => _filter = f),
                ),
          ],
        ),
        AsyncBody(
          value: ref.watch(tasksProvider),
          builder: (tasks) {
            final mine = me ?? 'patient';
            final shown = tasks
                .where(
                  (t) => switch (_filter) {
                    _Filter.open => t.isOpen,
                    _Filter.mine => t.isOpen && t.holders.contains(mine),
                    _Filter.done => t.isDone,
                  },
                )
                .toList();
            final hasChecklist = tasks.any((t) => t.fromChecklist);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (manages && !hasChecklist)
                  SectionCard(
                    key: const Key('checklist-card'),
                    title: tr.checklistTitle,
                    icon: Icons.fact_check_outlined,
                    color: AppColors.peachSoft,
                    subtitle: tr.checklistBody,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        key: const Key('checklist-add'),
                        onPressed: () => runMutation(
                          context,
                          ref,
                          (r) => r.care.addAfterLossChecklist(),
                          success: tr.checklistAdded,
                        ),
                        icon: const Icon(Icons.playlist_add),
                        label: Text(tr.checklistAdd),
                      ),
                    ),
                  ),
                if (manages && !hasChecklist) const SizedBox(height: 14),
                if (shown.isEmpty)
                  EmptyState(tr.tasksEmpty, icon: Icons.task_alt)
                else
                  for (final t in shown) ...[
                    _TaskTile(
                      task: t,
                      who: t.shared
                          ? tr.taskHelpers(t.holders.length, t.helpersNeeded)
                          : t.assignee == null
                          ? tr.taskUnassigned
                          : t.assignee == 'patient'
                          ? owner
                          : names[t.assignee] ?? tr.taskUnassigned,
                      canTake:
                          !manages &&
                          me != null &&
                          !t.full &&
                          !t.holders.contains(me),
                      canTick:
                          manages ||
                          t.holders.isEmpty ||
                          t.holders.contains(mine),
                      onTake: () => runMutation(
                        context,
                        ref,
                        (r) => r.care.claimTask(t.id),
                        success: tr.taskTaken,
                      ),
                      onGiveBack:
                          me != null && t.isOpen && t.holders.contains(me)
                          ? () => runMutation(
                              context,
                              ref,
                              (r) => r.care.releaseTask(t.id),
                              success: tr.taskGivenBack,
                            )
                          : null,
                      onEdit: manages
                          ? () => _editTask(context, ref, members, t)
                          : null,
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _TaskTile extends ConsumerWidget {
  const _TaskTile({
    required this.task,
    required this.who,
    required this.canTake,
    required this.canTick,
    required this.onTake,
    this.onGiveBack,
    this.onEdit,
  });

  final CareTask task;
  final String who;
  final bool canTake;
  final bool canTick;
  final VoidCallback onTake;
  final VoidCallback? onGiveBack;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final overdue = task.overdue(DateTime.now());
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: Key('task-${task.id}'),
        borderRadius: BorderRadius.circular(18),
        onTap: () => _showTask(context, task, who),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                key: Key('task-done-${task.id}'),
                value: task.isDone,
                onChanged: !canTick
                    ? null
                    : (v) => runMutation(
                        context,
                        ref,
                        (r) => r.care.updateTask(
                          task.id,
                          status: v == true ? 'done' : 'todo',
                        ),
                      ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    Text(
                      task.title,
                      style: t.titleSmall?.copyWith(
                        decoration: task.isDone
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (helpLabel(tr, task.category) case final kind?)
                          Text(kind, style: t.labelMedium),
                        Text(who, style: t.bodySmall),
                        if (task.dueOn != null)
                          Text(
                            tr.taskDue(fmtDate(task.dueOn)),
                            style: t.bodySmall?.copyWith(
                              color: overdue ? AppColors.danger : null,
                            ),
                          ),
                        if (task.isDone && task.doneBy != null)
                          Text(tr.taskDoneBy(task.doneBy!), style: t.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
              if (canTake && task.isOpen)
                TextButton(
                  key: Key('task-take-${task.id}'),
                  onPressed: onTake,
                  child: Text(task.shared ? tr.taskJoin : tr.taskTake),
                ),
              if (onGiveBack != null)
                TextButton(
                  key: Key('task-release-${task.id}'),
                  onPressed: onGiveBack,
                  child: Text(tr.taskGiveBack),
                ),
              if (onEdit != null)
                IconButton(
                  tooltip: tr.edit,
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 20),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The name of a help-request kind; null for older task categories.
String? helpLabel(AppLocalizations tr, String category) => switch (category) {
  'transport' => tr.helpTransport,
  'meals' => tr.helpMeals,
  'errands' => tr.helpErrands,
  'visiting' => tr.helpVisiting,
  'paperwork' => tr.helpPaperwork,
  _ => null,
};

void _showTask(BuildContext context, CareTask task, String who) {
  final tr = context.l10n;
  final t = Theme.of(context).textTheme;
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(task.title, style: t.titleLarge),
          const SizedBox(height: 6),
          Text(who, style: t.bodySmall),
          if (task.detail.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(task.detail, style: t.bodyMedium),
          ],
          if (task.place?.isNotEmpty ?? false) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.place_outlined, size: 18),
                const SizedBox(width: 6),
                Expanded(child: Text(task.place!, style: t.bodyMedium)),
              ],
            ),
          ] else if (task.placeHidden) ...[
            const SizedBox(height: 12),
            Text(tr.taskPlaceHidden, style: t.bodySmall),
          ],
        ],
      ),
    ),
  );
}

/// Adds a task, or for [existing] changes who has it and when it is due.
Future<void> _editTask(
  BuildContext context,
  WidgetRef ref,
  List<FamilyMember> members, [
  CareTask? existing,
]) async {
  final tr = context.l10n;
  final title = TextEditingController(text: existing?.title);
  final detail = TextEditingController(text: existing?.detail);
  final place = TextEditingController(text: existing?.place);
  String? assignee = existing?.assignee;
  var needed = existing?.helpersNeeded ?? 1;
  // Making it smaller never drops someone who already said yes.
  final fewest = existing?.holders.length ?? 0;
  DateTime? due = existing?.dueOn;
  var category = helpCategories.contains(existing?.category)
      ? existing!.category
      : 'other';
  final form = GlobalKey<FormState>();
  final joined = members.where((m) => m.joined).toList();
  final owner = ref.read(subjectProvider) == null
      ? tr.taskPatient
      : ref.read(familyViewProvider).value?.patientName ?? tr.taskPatient;

  final action = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setSheet) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing == null ? tr.taskAdd : tr.taskEdit,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                if (existing == null || !existing.fromChecklist) ...[
                  TextFormField(
                    key: const Key('task-title'),
                    controller: title,
                    enabled: existing == null,
                    decoration: InputDecoration(labelText: tr.taskTitleLabel),
                    validator: (v) =>
                        (v?.trim().isEmpty ?? true) ? tr.errRequired : null,
                  ),
                  const SizedBox(height: 12),
                  if (existing == null)
                    TextFormField(
                      key: const Key('task-detail'),
                      controller: detail,
                      minLines: 2,
                      maxLines: 5,
                      decoration: InputDecoration(
                        labelText: tr.taskDetailLabel,
                      ),
                    ),
                  const SizedBox(height: 12),
                ],
                if (existing == null) ...[
                  Text(
                    tr.taskKind,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final c in helpCategories)
                        ChoiceChip(
                          key: Key('task-kind-$c'),
                          label: Text(helpLabel(tr, c) ?? tr.catOther),
                          selected: category == c,
                          onSelected: (_) => setSheet(() => category = c),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                if (existing == null || !existing.fromChecklist) ...[
                  TextFormField(
                    key: const Key('task-place'),
                    controller: place,
                    maxLength: 300,
                    decoration: InputDecoration(
                      labelText: tr.taskPlaceLabel,
                      prefixIcon: const Icon(Icons.place_outlined),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        tr.taskHelpersNeeded,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                    IconButton(
                      key: const Key('task-helpers-less'),
                      onPressed: needed > 1 && needed > fewest
                          ? () => setSheet(() {
                              needed--;
                              if (needed == 1 && existing != null) {
                                assignee = existing.holders.firstOrNull;
                              }
                            })
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text(
                      '$needed',
                      key: const Key('task-helpers-count'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    IconButton(
                      key: const Key('task-helpers-more'),
                      onPressed: needed < 20
                          ? () => setSheet(() => needed++)
                          : null,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (needed > 1)
                  Text(
                    tr.taskHelpersSignUp,
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                else
                  DropdownButtonFormField<String?>(
                    isExpanded: true,
                    key: const Key('task-assignee'),
                    initialValue: assignee,
                    decoration: InputDecoration(labelText: tr.taskAssignee),
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(tr.taskUnassigned),
                      ),
                      DropdownMenuItem(value: 'patient', child: Text(owner)),
                      for (final m in joined)
                        DropdownMenuItem(value: m.id, child: Text(m.name)),
                    ],
                    onChanged: (v) => setSheet(() => assignee = v),
                  ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    key: const Key('task-due'),
                    onPressed: () async {
                      final now = DateTime.now();
                      final d = await showDatePicker(
                        context: context,
                        firstDate: now.subtract(const Duration(days: 365)),
                        lastDate: now.add(const Duration(days: 730)),
                        initialDate: due ?? now.add(const Duration(days: 7)),
                      );
                      if (d != null) {
                        setSheet(
                          () => due = DateTime(d.year, d.month, d.day, 12),
                        );
                      }
                    },
                    icon: const Icon(Icons.event, size: 18),
                    label: Text(
                      due == null ? tr.taskPickDue : tr.taskDue(fmtDate(due)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                InfoBanner(
                  tr.taskWhoSees,
                  key: const Key('task-who-sees'),
                  icon: Icons.visibility_outlined,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: [
                    FilledButton(
                      key: const Key('task-save'),
                      onPressed: () {
                        if (form.currentState?.validate() ?? true) {
                          Navigator.pop(context, 'save');
                        }
                      },
                      child: Text(tr.save),
                    ),
                    if (existing != null)
                      TextButton(
                        key: const Key('task-delete'),
                        onPressed: () => Navigator.pop(context, 'delete'),
                        child: Text(tr.delete),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  if (!context.mounted) return;
  if (action == 'save') {
    await runMutation(
      context,
      ref,
      (r) => existing == null
          ? r.care.addTask(
              title: title.text.trim(),
              detail: detail.text.trim(),
              category: category,
              assignee: needed > 1 ? null : assignee,
              dueOn: due,
              place: place.text.trim(),
              helpersNeeded: needed,
            )
          : r.care.updateTask(
              existing.id,
              helpersNeeded: needed == existing.helpersNeeded ? null : needed,
              assignee: needed > 1 ? null : assignee,
              clearAssignee: needed == 1 && assignee == null,
              dueOn: due,
              place: place.text.trim() == (existing.place ?? '')
                  ? null
                  : place.text.trim(),
            ),
      success: tr.saved,
    );
  } else if (action == 'delete') {
    await runMutation(context, ref, (r) => r.care.deleteTask(existing!.id));
  }
}
