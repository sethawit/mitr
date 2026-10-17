import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/care.dart';
import '../../theme/app_theme.dart';

class CaregiverTasksScreen extends ConsumerWidget {
  const CaregiverTasksScreen({super.key, this.afterDeathFocus = false});

  final bool afterDeathFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pid = ref.watch(currentUserProvider).patientId!;
    final patient = ref.watch(patientProvider(pid));
    final tasks = ref.watch(tasksProvider(pid));

    return DemoScaffold(
      title: afterDeathFocus ? 'สิ่งที่ครอบครัวต้องทำ' : 'งาน',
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
                    title: 'หลังการเสียชีวิต (SIMULATED)',
                    icon: Icons.volunteer_activism,
                    color: AppColors.wishesSoft,
                    subtitle: patient.value?.deathVerifiedAt == null
                        ? null
                        : 'เหตุการณ์จำลองเมื่อ ${fmtDateTime(patient.value!.deathVerifiedAt)} • '
                              'เสร็จแล้ว ${after.where((t) => t.isComplete).length}/${after.length}',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const InfoBanner(
                          'รายการช่วยจำเท่านั้น แอปไม่ได้แจ้งหน่วยงานราชการ ไม่กำหนดเส้นตาย '
                          'และไม่ได้ให้คำแนะนำทางกฎหมาย',
                        ),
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
                              label: const Text('ความประสงค์ที่ได้รับแบ่งปัน'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => context.go(
                                '/caregiver/shared-wishes/documents',
                              ),
                              icon: const Icon(Icons.folder_outlined),
                              label: const Text('เอกสาร'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => context.go(
                                '/caregiver/shared-wishes/insurance',
                              ),
                              icon: const Icon(Icons.shield_outlined),
                              label: const Text('ประกัน'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
            final dailySection = SectionCard(
              title: 'งานดูแลประจำวัน',
              icon: Icons.checklist,
              child: daily.isEmpty
                  ? const Text('ไม่มีงาน')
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
                  const EmptyState(
                    'ยังไม่มีรายการหลังการเสียชีวิต\n(แสดงเมื่อผู้ดูแลระบบสาธิตจำลองเหตุการณ์ และคุณเป็นผู้ได้รับมอบหมาย)',
                  ),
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
    final c = TextEditingController(text: task.note);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(task.title),
        content: TextField(
          controller: c,
          maxLines: 3,
          decoration: const InputDecoration(labelText: 'บันทึก'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('บันทึก'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await runMutation(
        context,
        ref,
        (r) => r.care.updateTask(patientId, task.id, note: c.text.trim()),
        success: 'บันทึกโน้ตแล้ว',
      );
    }
    c.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                'โน้ต: ${task.note}',
            ].join('\n'),
          ),
          secondary: IconButton(
            tooltip: 'เพิ่มโน้ต',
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
              label: const Text('เลือกผู้จัดงานและขอใบเสนอราคา'),
            ),
          ),
      ],
    );
  }
}
