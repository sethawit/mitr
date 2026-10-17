import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/wishes.dart';
import '../../theme/app_theme.dart';
import 'what_matters_card.dart';
import '../../l10n/l10n.dart';

const eLivingWillUrl = 'https://e-livingwill.nationalhealth.or.th/';

Future<void> openOfficialLivingWill(BuildContext context) async {
  final ok = await launchUrl(
    Uri.parse(eLivingWillUrl),
    mode: LaunchMode.externalApplication,
  );
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.openLinkFailed(eLivingWillUrl))),
    );
  }
}

class LivingWillScreen extends ConsumerStatefulWidget {
  const LivingWillScreen({super.key});

  @override
  ConsumerState<LivingWillScreen> createState() => _LivingWillScreenState();
}

class _LivingWillScreenState extends ConsumerState<LivingWillScreen> {
  AppLocalizations get tr => context.l10n;

  final _title = TextEditingController();
  final _type = TextEditingController();
  final _ref = TextEditingController();
  DateTime? _date;
  LivingWillStatus? _status;
  bool _loaded = false;

  @override
  void dispose() {
    _title.dispose();
    _type.dispose();
    _ref.dispose();
    super.dispose();
  }

  void _prefill(LivingWill lw) {
    if (_loaded) return;
    _loaded = true;
    _status = lw.status;
    final d = lw.documentRef;
    if (d != null) {
      _title.text = d.title;
      _type.text = d.documentType;
      _ref.text = d.reference ?? '';
      _date = d.date;
    }
  }

  Future<void> _save(String pid) async {
    final hasDoc = _title.text.trim().isNotEmpty;
    if (_status == LivingWillStatus.formalDocumentRecorded && !hasDoc) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr.lwDocTitleRequired)));
      return;
    }
    await runMutation(
      context,
      ref,
      (r) => r.wishes.updateLivingWill(
        pid,
        _status!,
        hasDoc
            ? DocumentRef(
                title: _title.text.trim(),
                documentType: _type.text.trim().isEmpty
                    ? tr.lwDefaultDocType
                    : _type.text.trim(),
                date: _date,
                reference: _ref.text.trim().isEmpty ? null : _ref.text.trim(),
              )
            : null,
      ),
      success: tr.lwSaved,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final pid = ref.watch(currentUserProvider).patientId!;
    final lw = ref.watch(livingWillProvider(pid));
    if (lw.hasValue) _prefill(lw.value!);

    return DemoScaffold(
      title: 'Living Will',
      children: [
        SectionCard(
          title: tr.lwDifferenceTitle,
          icon: Icons.school_outlined,
          child: Text(tr.lwExplainer),
        ),
        Card(
          color: AppColors.wishesSoft,
          child: ListTile(
            key: const Key('open-e-living-will'),
            leading: const Icon(Icons.open_in_new, color: AppColors.wishes),
            title: Text(tr.lwOpenOfficial),
            subtitle: Text('$eLivingWillUrl\n${tr.lwOpensInBrowser}'),
            isThreeLine: true,
            onTap: () => openOfficialLivingWill(context),
          ),
        ),
        WhatMattersCard(patientId: pid),
        AsyncBody(
          value: lw,
          builder: (current) => SectionCard(
            title: tr.myStatus,
            icon: Icons.checklist,
            subtitle: tr.lastUpdated(fmtDateTime(current.updatedAt)),
            child: RadioGroup<LivingWillStatus>(
              groupValue: _status,
              onChanged: (v) => setState(() => _status = v),
              child: Column(
                children: [
                  for (final s in LivingWillStatus.values)
                    RadioListTile<LivingWillStatus>(
                      key: Key('lw-status-${s.code}'),
                      value: s,
                      contentPadding: EdgeInsets.zero,
                      title: Text(s.label(tr)),
                    ),
                ],
              ),
            ),
          ),
        ),
        SectionCard(
          title: tr.lwFormalRefTitle,
          icon: Icons.description_outlined,
          subtitle: tr.lwFormalRefSubtitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const Key('lw-doc-title'),
                controller: _title,
                decoration: InputDecoration(labelText: tr.docTitle),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _type,
                decoration: InputDecoration(
                  labelText: tr.docType,
                  hintText: tr.docTypeHint,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _ref,
                decoration: InputDecoration(
                  labelText: tr.docReference,
                  hintText: tr.docReferenceHint,
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  _date == null ? tr.pickDocDate : tr.dateValue(fmtDate(_date)),
                ),
                onPressed: () async {
                  final d = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                    initialDate: _date ?? DateTime.now(),
                  );
                  if (d != null) setState(() => _date = d);
                },
              ),
            ],
          ),
        ),
        FilledButton(
          key: const Key('lw-save'),
          onPressed: _status == null ? null : () => _save(pid),
          child: Text(tr.save),
        ),
      ],
    );
  }
}
