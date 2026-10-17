import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/widgets/common.dart';
import '../../data/models/care.dart';
import '../../l10n/l10n.dart';

/// Daily quick status: comfortable / some_symptoms / need_help (text only).
class CheckInCard extends ConsumerStatefulWidget {
  const CheckInCard({super.key, required this.patientId});

  final String patientId;

  @override
  ConsumerState<CheckInCard> createState() => _CheckInCardState();
}

class _CheckInCardState extends ConsumerState<CheckInCard> {
  AppLocalizations get tr => context.l10n;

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
      success: tr.checkInSaved,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved == null) return;
    if (saved.status == 'need_help') {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(tr.checkInNeedHelp),
          content: Text('${tr.needHelpBody}\n\n${tr.monitoringDisclaimer}'),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(tr.understood),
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
    final tr = context.l10n;
    return SectionCard(
      title: tr.checkInToday,
      icon: Icons.wb_sunny_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final code in checkInCodes)
                ChoiceChip(
                  key: Key('checkin-$code'),
                  label: Text(checkInLabel(tr, code)),
                  selected: _status == code,
                  onSelected: (_) => setState(() => _status = code),
                ),
            ],
          ),
          if (_status != null) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              decoration: InputDecoration(labelText: tr.extraNoteOptional),
            ),
            const SizedBox(height: 8),
            FilledButton(
              key: const Key('checkin-submit'),
              onPressed: _saving ? null : _submit,
              child: Text(_saving ? tr.saving : tr.saveCheckIn),
            ),
          ],
        ],
      ),
    );
  }
}
