import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/care.dart';
import '../../theme/app_theme.dart';
import '../../l10n/l10n.dart';

class CaregiverTasksScreen extends ConsumerWidget {
  const CaregiverTasksScreen({super.key, this.afterDeathFocus = false});

  final bool afterDeathFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final pid = ref.watch(currentUserProvider).patientId!;
    final patient = ref.watch(patientProvider(pid));
    final tasks = ref.watch(tasksProvider(pid));

    return DemoScaffold(
      title: afterDeathFocus ? tr.familyChecklistTitle : tr.navTasks,
      children: [
        AsyncBody(
          value: tasks,
          builder: (list) {
            final daily = list
                .where((t) => t.category == 'daily_care')
                .toList();
            final after = list
                .where((t) => t.category == 'after_death')
                .toList();
            final afterSection = after.isEmpty
                ? null
                : SectionCard(
                    key: const Key('after-death-tasks'),
                    title: tr.afterDeathTitle,
                    icon: Icons.volunteer_activism,
                    color: AppColors.wishesSoft,
                    subtitle: patient.value?.deathVerifiedAt == null
                        ? null
                        : '${tr.simulatedAt(fmtDateTime(patient.value!.deathVerifiedAt))} • '
                              '${tr.doneNofM('${after.where((t) => t.isComplete).length}', '${after.length}')}',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        InfoBanner(tr.afterDeathDisclaimer),
                        const SizedBox(height: 8),
                        for (final t in after)
                          _TaskTile(patientId: pid, task: t),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () =>
                                  context.go('/caregiver/shared-wishes'),
                              icon: const Icon(Icons.favorite_outline),
                              label: Text(tr.sharedWishesTitle),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => context.go(
                                '/caregiver/shared-wishes/documents',
                              ),
                              icon: const Icon(Icons.folder_outlined),
                              label: Text(tr.documentsShort),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => context.go(
                                '/caregiver/shared-wishes/insurance',
                              ),
                              icon: const Icon(Icons.shield_outlined),
                              label: Text(tr.scopeInsurance),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
            final dailySection = SectionCard(
              title: tr.dailyCare,
              icon: Icons.checklist,
              child: daily.isEmpty
                  ? Text(tr.noTasks)
                  : Column(
                      children: [
                        for (final t in daily)
                          _TaskTile(patientId: pid, task: t),
                      ],
                    ),
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (afterDeathFocus && afterSection == null)
                  EmptyState(tr.noAfterDeathTasks),
                ?afterSection,
                const SizedBox(height: 12),
                dailySection,
              ],
            );
          },
        ),
      ],
    );
  }
}

class _TaskTile extends ConsumerWidget {
  const _TaskTile({required this.patientId, required this.task});

  final String patientId;
  final FamilyTask task;

  Future<void> _editNote(BuildContext context, WidgetRef ref) async {
    final tr = context.l10n;
    final c = TextEditingController(text: task.note);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(task.title),
        content: TextField(
          controller: c,
          maxLines: 3,
          decoration: InputDecoration(labelText: tr.save),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.save),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await runMutation(
        context,
        ref,
        (r) => r.care.updateTask(patientId, task.id, note: c.text.trim()),
        success: tr.noteSaved,
      );
    }
    c.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final isFuneral = task.id.startsWith('ad-funeral');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          key: Key('task-${task.id}'),
          contentPadding: EdgeInsets.zero,
          value: task.isComplete,
          onChanged: (v) => runMutation(
            context,
            ref,
            (r) =>
                r.care.updateTask(patientId, task.id, isComplete: v ?? false),
          ),
          title: Text(
            task.title,
            style: task.isComplete
                ? const TextStyle(decoration: TextDecoration.lineThrough)
                : null,
          ),
          subtitle: Text(
            [
              if (task.description != null) task.description!,
              if (task.note != null && task.note!.isNotEmpty)
                tr.noteValue(task.note!),
            ].join('\n'),
          ),
          secondary: IconButton(
            tooltip: tr.addNote,
            icon: const Icon(Icons.edit_note),
            onPressed: () => _editNote(context, ref),
          ),
        ),
        if (isFuneral)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const Key('task-open-funeral'),
              onPressed: () => context.go('/caregiver/tasks/funeral'),
              icon: const Icon(Icons.request_quote_outlined),
              label: Text(tr.chooseOrganizerAndQuote),
            ),
          ),
      ],
    );
  }
}
