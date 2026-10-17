import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/demo/red_flag_rules.dart';
import '../../core/format.dart';
import '../../core/widgets/common.dart';
import '../../data/models/care.dart';
import '../../data/models/people.dart';
import '../../theme/app_theme.dart';

/// TEXT-ONLY structured symptom entry plus free-text note. Used by patient
/// and caregiver; reporter identity and source are captured explicitly.
class SymptomForm extends ConsumerStatefulWidget {
  const SymptomForm({
    super.key,
    required this.patientId,
    required this.onChemotherapy,
    this.onSaved,
  });

  final String patientId;
  final bool onChemotherapy;
  final VoidCallback? onSaved;

  @override
  ConsumerState<SymptomForm> createState() => _SymptomFormState();
}

class _SymptomFormState extends ConsumerState<SymptomForm> {
  final _formKey = GlobalKey<FormState>();
  final _text = TextEditingController();
  final _temp = TextEditingController();
  final _frequency = TextEditingController();
  final _impact = TextEditingController();
  final _actions = TextEditingController();
  final _outcome = TextEditingController();
  SymptomType? _symptom;
  String _severity = 'mild';
  String _trend = 'same';
  String _source = 'caregiver_observed';
  DateTime _occurred = DateTime.now();
  bool _needHelp = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_text, _temp, _frequency, _impact, _actions, _outcome]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _v(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _submit() async {
    if (_symptom == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('กรุณาเลือกอาการ')));
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(currentUserProvider);
    final isPatient = user.role == UserRole.patient;
    setState(() => _saving = true);
    final result = await runMutation(
      context,
      ref,
      (r) => r.symptoms.addSymptom(
        SymptomReport(
          id: '',
          patientId: widget.patientId,
          reporterId: user.id,
          reporterName: user.name,
          reporterRole: user.role,
          reporterSource: isPatient ? 'patient_self_report' : _source,
          symptom: _symptom!,
          freeText: _text.text.trim(),
          occurredAt: _occurred,
          onsetAt: _occurred,
          submittedAt: DateTime.now(),
          severity: _severity,
          trend: _trend,
          frequency: _v(_frequency),
          temperatureC: double.tryParse(_temp.text.trim()),
          dailyImpact: _v(_impact),
          actionsTaken: _v(_actions),
          outcome: _v(_outcome),
          needHelp: _needHelp,
        ),
      ),
      success: 'บันทึกรายงานอาการแล้ว',
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (result == null) return;

    final flag = evaluateRedFlag(
      result.report,
      onChemotherapy: widget.onChemotherapy,
    );
    if (flag != null || result.alert != null) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(
            Icons.warning_amber,
            color: AppColors.warning,
            size: 40,
          ),
          title: const Text('คำแนะนำเร่งด่วน (DEMO)'),
          content: Text(
            [
              flag?.instruction ?? result.alert!.message,
              if (result.alert != null)
                'ระบบสร้างการแจ้งเตือนสาธิตในแอปแล้ว ยังไม่มีพยาบาลตรวจดูจนกว่าจะกดรับทราบ '
                    'และไม่มีการโทรแจ้งฉุกเฉินใด ๆ',
              monitoringDisclaimer,
            ].join('\n\n'),
          ),
          actions: [
            FilledButton(
              key: const Key('red-flag-ok'),
              onPressed: () => Navigator.pop(context),
              child: const Text('เข้าใจแล้ว'),
            ),
          ],
        ),
      );
    }
    if (!mounted) return;
    _formKey.currentState!.reset();
    for (final c in [_text, _temp, _frequency, _impact, _actions, _outcome]) {
      c.clear();
    }
    setState(() {
      _symptom = null;
      _needHelp = false;
      _occurred = DateTime.now();
    });
    widget.onSaved?.call();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final isPatient = user.role == UserRole.patient;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoBanner(
            monitoringDisclaimer,
            icon: Icons.warning_amber,
            color: AppColors.warning,
          ),
          const SizedBox(height: 12),
          Text(
            'ผู้รายงาน: ${user.name}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (!isPatient) ...[
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'caregiver_observed',
                  label: Text('ฉันสังเกตเห็นเอง'),
                ),
                ButtonSegment(
                  value: 'caregiver_relayed',
                  label: Text('ผู้ป่วยเล่าให้ฟัง'),
                ),
              ],
              selected: {_source},
              onSelectionChanged: (s) => setState(() => _source = s.first),
            ),
          ],
          const SizedBox(height: 12),
          const Text('อาการ'),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in SymptomType.values)
                ChoiceChip(
                  key: Key('symptom-${s.code}'),
                  label: Text(s.labelTh),
                  selected: _symptom == s,
                  onSelected: (_) => setState(() => _symptom = s),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (_symptom == SymptomType.fever)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextFormField(
                key: const Key('symptom-temp'),
                controller: _temp,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'อุณหภูมิที่วัดได้ (°C)',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final t = double.tryParse(v.trim());
                  if (t == null || t < 30 || t > 45) {
                    return 'กรุณากรอกตัวเลข 30–45';
                  }
                  return null;
                },
              ),
            ),
          TextFormField(
            key: const Key('symptom-text'),
            controller: _text,
            minLines: 3,
            maxLines: 6,
            decoration: InputDecoration(
              labelText: 'เล่าอาการด้วยคำของคุณ',
              hintText: _symptom == SymptomType.other
                  ? 'เช่น แผลในปาก กลืนลำบาก ผื่น ชาปลายมือ เลือดออก ปัสสาวะ อารมณ์ ความจำ'
                  : 'เกิดอะไรขึ้น เป็นมากแค่ไหน',
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'กรุณาเล่าอาการสั้น ๆ' : null,
          ),
          const SizedBox(height: 12),
          const Text('ความรุนแรง'),
          SegmentedButton<String>(
            segments: [
              for (final e in severityLabels.entries)
                ButtonSegment(
                  value: e.key,
                  label: Text(e.value, key: Key('severity-${e.key}')),
                ),
            ],
            selected: {_severity},
            onSelectionChanged: (s) => setState(() => _severity = s.first),
          ),
          const SizedBox(height: 12),
          const Text('แนวโน้ม'),
          SegmentedButton<String>(
            segments: [
              for (final e in trendLabels.entries)
                ButtonSegment(value: e.key, label: Text(e.value)),
            ],
            selected: {_trend},
            onSelectionChanged: (s) => setState(() => _trend = s.first),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.schedule),
            label: Text('เกิดอาการเมื่อ: ${fmtDateTime(_occurred)}'),
            onPressed: () async {
              final d = await showDatePicker(
                context: context,
                firstDate: DateTime.now().subtract(const Duration(days: 30)),
                lastDate: DateTime.now(),
                initialDate: _occurred,
              );
              if (d != null) setState(() => _occurred = d);
            },
          ),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text('รายละเอียดเพิ่มเติม (ไม่บังคับ)'),
            children: [
              TextFormField(
                controller: _frequency,
                decoration: const InputDecoration(
                  labelText: 'ความถี่',
                  hintText: 'เช่น วันละ 3 ครั้ง',
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _impact,
                decoration: const InputDecoration(
                  labelText: 'ผลต่อกิจวัตรประจำวัน',
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _actions,
                decoration: const InputDecoration(
                  labelText: 'ทำอะไรไปแล้วบ้าง',
                  hintText: 'เช่น กินยาแก้ปวด',
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _outcome,
                decoration: const InputDecoration(labelText: 'ผลหลังทำ'),
              ),
              const SizedBox(height: 8),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('ต้องการให้ทีมรักษาติดต่อกลับ'),
            value: _needHelp,
            onChanged: (v) => setState(() => _needHelp = v),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            key: const Key('symptom-submit'),
            onPressed: _saving ? null : _submit,
            icon: const Icon(Icons.send),
            label: Text(_saving ? 'กำลังบันทึก…' : 'ส่งรายงานอาการ'),
          ),
        ],
      ),
    );
  }
}
