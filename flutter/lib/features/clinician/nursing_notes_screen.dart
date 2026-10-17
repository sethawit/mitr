import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/mock/seed.dart';
import '../../data/models/care.dart';
import '../symptoms/symptom_timeline.dart';
import '../../l10n/l10n.dart';

/// Draft from selected reports -> edit short SOAP -> SIMULATED sign ->
/// addendum. Not EHR attestation.
class NursingNotesScreen extends ConsumerStatefulWidget {
  const NursingNotesScreen({super.key, this.patientId});

  final String? patientId;

  @override
  ConsumerState<NursingNotesScreen> createState() => _NursingNotesScreenState();
}

class _NursingNotesScreenState extends ConsumerState<NursingNotesScreen> {
  AppLocalizations get tr => context.l10n;

  late String _pid = widget.patientId ?? DemoIds.patient;
  final _selected = <String>{};

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final me = ref.watch(currentUserProvider);
    final roster = ref.watch(rosterProvider);
    final reports = ref.watch(symptomsProvider((patientId: _pid, days: 30)));
    final notes = ref.watch(notesProvider(_pid));

    return DemoScaffold(
      title: tr.navNotes,
      maxWidth: 1000,
      children: [
        AsyncBody(
          value: roster,
          builder: (list) => DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _pid,
            decoration: InputDecoration(labelText: tr.rolePatient),
            items: [
              for (final r in list)
                DropdownMenuItem(
                  value: r.patient.id,
                  child: Text(r.patient.displayName),
                ),
            ],
            onChanged: (v) => setState(() {
              _pid = v ?? _pid;
              _selected.clear();
            }),
          ),
        ),
        SectionCard(
          title: tr.selectReportsForNote,
          icon: Icons.checklist,
          child: AsyncBody(
            value: reports,
            builder: (list) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (list.isEmpty) Text(tr.noSymptomReports),
                SymptomTimeline(
                  reports: list,
                  selectable: true,
                  selected: _selected,
                  onToggle: (id) => setState(
                    () => _selected.contains(id)
                        ? _selected.remove(id)
                        : _selected.add(id),
                  ),
                ),
                FilledButton.icon(
                  key: const Key('create-draft-note'),
                  onPressed: _selected.isEmpty
                      ? null
                      : () async {
                          await runMutation(
                            context,
                            ref,
                            (r) => r.clinic.createDraftNote(
                              _pid,
                              me.id,
                              _selected.toList(),
                            ),
                            success: tr.noteDraftCreated,
                          );
                          if (mounted) setState(_selected.clear);
                        },
                  icon: const Icon(Icons.auto_fix_high),
                  label: Text(tr.draftFromNReports('${_selected.length}')),
                ),
              ],
            ),
          ),
        ),
        AsyncBody(
          value: notes,
          builder: (list) => list.isEmpty
              ? EmptyState(tr.noNotesForPatient)
              : Column(
                  children: [
                    for (final n in list)
                      _NoteEditor(
                        key: ValueKey('${n.id}-${n.updatedAt}'),
                        note: n,
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _NoteEditor extends ConsumerStatefulWidget {
  const _NoteEditor({super.key, required this.note});

  final NursingNote note;

  @override
  ConsumerState<_NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends ConsumerState<_NoteEditor> {
  AppLocalizations get tr => context.l10n;

  late final _s = TextEditingController(text: widget.note.subjective);
  late final _o = TextEditingController(text: widget.note.objective);
  late final _a = TextEditingController(text: widget.note.assessment);
  late final _p = TextEditingController(text: widget.note.plan);
  final _addendum = TextEditingController();

  @override
  void dispose() {
    for (final c in [_s, _o, _a, _p, _addendum]) {
      c.dispose();
    }
    super.dispose();
  }

  NursingNote get _edited => widget.note.copyWith(
    subjective: _s.text,
    objective: _o.text,
    assessment: _a.text,
    plan: _p.text,
  );

  Future<void> _sign() async {
    final ok = await confirmDialog(
      context,
      title: tr.signConfirmTitle,
      body: tr.signConfirmBody,
      confirm: tr.signSimulated,
    );
    if (!ok || !mounted) return;
    final saved = await runMutation(
      context,
      ref,
      (r) => r.clinic.updateNote(_edited),
    );
    if (saved != null && mounted) {
      await runMutation(
        context,
        ref,
        (r) => r.clinic.signNote(saved.id),
        success: tr.signedDone,
      );
    }
  }

  Widget _field(
    String label,
    TextEditingController c,
    String key, {
    String? hint,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: TextField(
      key: Key('note-$key-${widget.note.id}'),
      controller: c,
      readOnly: widget.note.isSigned,
      minLines: 2,
      maxLines: 8,
      decoration: InputDecoration(labelText: label, hintText: hint),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final n = widget.note;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SectionCard(
        title: tr.noteTitle(n.id),
        icon: Icons.description_outlined,
        subtitle:
            '${tr.sources(n.sourceIds.join(', '))} • ${tr.updatedAt(fmtDateTime(n.updatedAt))}',
        trailing: StatusChip(
          n.isSigned ? tr.signedAt(fmtDateTime(n.signedAt)) : tr.statusDraft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!n.isSigned) InfoBanner(tr.noteDraftNotice),
            const SizedBox(height: 8),
            _field('S — Subjective', _s, 's'),
            _field('O — Objective', _o, 'o', hint: tr.objectiveHint),
            _field('A — Assessment', _a, 'a'),
            _field('P — Plan', _p, 'p'),
            if (!n.isSigned)
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton(
                    key: Key('note-save-${n.id}'),
                    onPressed: () => runMutation(
                      context,
                      ref,
                      (r) => r.clinic.updateNote(_edited),
                      success: tr.draftSaved2,
                    ),
                    child: Text(tr.saveDraftShort),
                  ),
                  FilledButton.icon(
                    key: Key('note-sign-${n.id}'),
                    onPressed: _sign,
                    icon: const Icon(Icons.draw_outlined),
                    label: Text(tr.signSimulatedButton),
                  ),
                ],
              )
            else ...[
              for (final a in n.addenda)
                Builder(
                  builder: (context) {
                    final parts = a.split('|');
                    final at = parts.length > 1
                        ? DateTime.tryParse(parts.first)
                        : null;
                    return InfoBanner(
                      'Addendum ${at == null ? '' : fmtDateTime(at)}: ${parts.length > 1 ? parts.sublist(1).join('|') : a}',
                    );
                  },
                ),
              const SizedBox(height: 8),
              TextField(
                key: Key('addendum-${n.id}'),
                controller: _addendum,
                decoration: InputDecoration(labelText: tr.addAddendum),
              ),
              const SizedBox(height: 8),
              FilledButton.tonal(
                key: Key('addendum-save-${n.id}'),
                onPressed: () {
                  if (_addendum.text.trim().isEmpty) return;
                  runMutation(
                    context,
                    ref,
                    (r) => r.clinic.addAddendum(n.id, _addendum.text.trim()),
                    success: tr.addendumAdded,
                  );
                },
                child: Text(tr.saveAddendum),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
