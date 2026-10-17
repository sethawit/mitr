import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/demo/red_flag_rules.dart';
import '../../core/widgets/common.dart';
import '../../data/models/care.dart';

/// Daily quick status: comfortable / some_symptoms / need_help (text only).
class CheckInCard extends ConsumerStatefulWidget {
  const CheckInCard({super.key, required this.patientId});

  final String patientId;

  @override
  ConsumerState<CheckInCard> createState() => _CheckInCardState();
}

class _CheckInCardState extends ConsumerState<CheckInCard> {
  final _note = TextEditingController();
  String? _status;
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final user = ref.read(currentUserProvider);
    setState(() => _saving = true);
    final saved = await runMutation(
      context,
      ref,
      (r) => r.symptoms.addCheckIn(
        CheckIn(
          id: '',
          patientId: widget.patientId,
          status: _status!,
          reportedBy: user.id,
          reporterRole: user.role,
          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
          recordedAt: DateTime.now(),
        ),
      ),
      success: 'บันทึกการเช็กอินแล้ว',
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved == null) return;
    if (saved.status == 'need_help') {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('ต้องการความช่วยเหลือ'),
          content: const Text(
            'ระบบสร้างการแจ้งเตือนสาธิต (DEMO) ให้ทีมพยาบาลเห็นในแอปแล้ว '
            'แต่ยังไม่มีใครตรวจดูจนกว่าพยาบาลจะกดรับทราบ\n\n$monitoringDisclaimer',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('เข้าใจแล้ว'),
            ),
          ],
        ),
      );
    }
    setState(() {
      _status = null;
      _note.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'เช็กอินวันนี้',
      icon: Icons.wb_sunny_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in checkInLabels.entries)
                ChoiceChip(
                  key: Key('checkin-${e.key}'),
                  label: Text(e.value),
                  selected: _status == e.key,
                  onSelected: (_) => setState(() => _status = e.key),
                ),
            ],
          ),
          if (_status != null) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              decoration: const InputDecoration(
                labelText: 'บันทึกเพิ่มเติม (ไม่บังคับ)',
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: const Key('checkin-submit'),
              onPressed: _saving ? null : _submit,
              child: Text(_saving ? 'กำลังบันทึก…' : 'บันทึกเช็กอิน'),
            ),
          ],
        ],
      ),
    );
  }
}
