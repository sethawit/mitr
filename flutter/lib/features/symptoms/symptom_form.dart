import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/demo/red_flag_rules.dart';
import '../../core/format.dart';
import '../../core/widgets/common.dart';
import '../../data/models/care.dart';
import '../../data/models/people.dart';
import '../../theme/app_theme.dart';
import '../../l10n/l10n.dart';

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
  AppLocalizations get tr => context.l10n;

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
      ).showSnackBar(SnackBar(content: Text(tr.chooseSymptom)));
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
      success: tr.symptomSaved,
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
          title: Text(tr.urgentAdvice),
          content: Text(
            [
              flag?.instruction(tr) ?? alertText(tr, result.alert!),
              if (result.alert != null) tr.redFlagAlertCreated,
              tr.monitoringDisclaimer,
            ].join('\n\n'),
          ),
          actions: [
            FilledButton(
              key: const Key('red-flag-ok'),
              onPressed: () => Navigator.pop(context),
              child: Text(tr.understood),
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
    final tr = context.l10n;
    final user = ref.watch(currentUserProvider);
    final isPatient = user.role == UserRole.patient;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoBanner(
            tr.monitoringDisclaimer,
            icon: Icons.warning_amber,
            color: AppColors.warning,
          ),
          const SizedBox(height: 12),
          Text(
            tr.reporterValue(user.name),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (!isPatient) ...[
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'caregiver_observed',
                  label: Text(tr.iObserved),
                ),
                ButtonSegment(
                  value: 'caregiver_relayed',
                  label: Text(tr.patientToldMe),
                ),
              ],
              selected: {_source},
              onSelectionChanged: (s) => setState(() => _source = s.first),
            ),
          ],
          const SizedBox(height: 12),
          Text(tr.navSymptoms),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in SymptomType.values)
                ChoiceChip(
                  key: Key('symptom-${s.code}'),
                  label: Text(s.label(tr)),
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
                decoration: InputDecoration(labelText: tr.measuredTemp),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final t = double.tryParse(v.trim());
                  if (t == null || t < 30 || t > 45) {
                    return tr.tempRange;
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
              labelText: tr.describeSymptom,
              hintText: _symptom == SymptomType.other
                  ? tr.otherSymptomHint
                  : tr.symptomHint,
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? tr.describeShort : null,
          ),
          const SizedBox(height: 12),
          Text(tr.severity),
          SegmentedButton<String>(
            segments: [
              for (final code in severityCodes)
                ButtonSegment(
                  value: code,
                  label: Text(
                    severityLabel(tr, code),
                    key: Key('severity-$code'),
                  ),
                ),
            ],
            selected: {_severity},
            onSelectionChanged: (s) => setState(() => _severity = s.first),
          ),
          const SizedBox(height: 12),
          Text(tr.trend),
          SegmentedButton<String>(
            segments: [
              for (final code in trendCodes)
                ButtonSegment(value: code, label: Text(trendLabel(tr, code))),
            ],
            selected: {_trend},
            onSelectionChanged: (s) => setState(() => _trend = s.first),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.schedule),
            label: Text(tr.occurredAt(fmtDateTime(_occurred))),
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
            title: Text(tr.moreDetailsOptional),
            children: [
              TextFormField(
                controller: _frequency,
                decoration: InputDecoration(
                  labelText: tr.frequency,
                  hintText: tr.frequencyHint,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _impact,
                decoration: InputDecoration(labelText: tr.dailyImpact),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _actions,
                decoration: InputDecoration(
                  labelText: tr.actionsTaken,
                  hintText: tr.actionsHint,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _outcome,
                decoration: InputDecoration(labelText: tr.outcome),
              ),
              const SizedBox(height: 8),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(tr.wantCallback),
            value: _needHelp,
            onChanged: (v) => setState(() => _needHelp = v),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            key: const Key('symptom-submit'),
            onPressed: _saving ? null : _submit,
            icon: const Icon(Icons.send),
            label: Text(_saving ? tr.saving : tr.submitSymptom),
          ),
        ],
      ),
    );
  }
}
