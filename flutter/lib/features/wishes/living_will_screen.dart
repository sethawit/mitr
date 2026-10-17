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

const eLivingWillUrl = 'https://e-livingwill.nationalhealth.or.th/';

Future<void> openOfficialLivingWill(BuildContext context) async {
  final ok = await launchUrl(
    Uri.parse(eLivingWillUrl),
    mode: LaunchMode.externalApplication,
  );
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('เปิดลิงก์ไม่สำเร็จ: $eLivingWillUrl')),
    );
  }
}

class LivingWillScreen extends ConsumerStatefulWidget {
  const LivingWillScreen({super.key});

  @override
  ConsumerState<LivingWillScreen> createState() => _LivingWillScreenState();
}

class _LivingWillScreenState extends ConsumerState<LivingWillScreen> {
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'กรุณากรอกชื่อเอกสารทางการก่อนเลือกสถานะ "บันทึกข้อมูลเอกสารทางการแล้ว"',
          ),
        ),
      );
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
                    ? 'หนังสือแสดงเจตนา'
                    : _type.text.trim(),
                date: _date,
                reference: _ref.text.trim().isEmpty ? null : _ref.text.trim(),
              )
            : null,
      ),
      success: 'บันทึกสถานะ Living Will แล้ว',
    );
  }

  @override
  Widget build(BuildContext context) {
    final pid = ref.watch(currentUserProvider).patientId!;
    final lw = ref.watch(livingWillProvider(pid));
    if (lw.hasValue) _prefill(lw.value!);

    return DemoScaffold(
      title: 'Living Will',
      children: [
        SectionCard(
          title: 'ความประสงค์ล่วงหน้า กับ Living Will ทางกฎหมาย ต่างกันอย่างไร',
          icon: Icons.school_outlined,
          child: const Text(
            '• ความประสงค์ล่วงหน้า (advance care preferences): สิ่งที่คุณบันทึกในแอปนี้ '
            'ช่วยให้ครอบครัวและทีมรักษาเข้าใจคุณ แต่ยังไม่มีผลทางกฎหมาย\n'
            '• Living Will / หนังสือแสดงเจตนาฯ: เอกสารตามกฎหมายที่ทำผ่านช่องทางทางการ '
            'แอปนี้ไม่ได้เชื่อมต่อกับระบบนั้น\n'
            '• พินัยกรรม (Last Will): เรื่องทรัพย์สินและมรดก เป็นเอกสารคนละประเภท',
          ),
        ),
        Card(
          color: AppColors.wishesSoft,
          child: ListTile(
            key: const Key('open-e-living-will'),
            leading: const Icon(Icons.open_in_new, color: AppColors.wishes),
            title: const Text('เปิดเว็บไซต์ e-Living Will ทางการ'),
            subtitle: const Text(
              '$eLivingWillUrl\n(เปิดในเบราว์เซอร์ — ไม่มีการเชื่อมต่อข้อมูล)',
            ),
            isThreeLine: true,
            onTap: () => openOfficialLivingWill(context),
          ),
        ),
        WhatMattersCard(patientId: pid),
        AsyncBody(
          value: lw,
          builder: (current) => SectionCard(
            title: 'สถานะของฉัน',
            icon: Icons.checklist,
            subtitle: 'อัปเดตล่าสุด ${fmtDateTime(current.updatedAt)}',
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
                      title: Text(s.labelTh),
                    ),
                ],
              ),
            ),
          ),
        ),
        SectionCard(
          title: 'ข้อมูลอ้างอิงเอกสารทางการ (ถ้ามี)',
          icon: Icons.description_outlined,
          subtitle: 'บันทึกเฉพาะข้อมูลอ้างอิง — ไม่มีการอัปโหลดไฟล์ในต้นแบบนี้',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const Key('lw-doc-title'),
                controller: _title,
                decoration: const InputDecoration(labelText: 'ชื่อเอกสาร'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _type,
                decoration: const InputDecoration(
                  labelText: 'ประเภทเอกสาร',
                  hintText: 'เช่น หนังสือแสดงเจตนาฯ มาตรา 12',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _ref,
                decoration: const InputDecoration(
                  labelText: 'เลขอ้างอิง / ที่เก็บเอกสาร',
                  hintText: 'mock://... หรือ "เก็บที่บ้าน"',
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  _date == null
                      ? 'เลือกวันที่ทำเอกสาร'
                      : 'วันที่: ${fmtDate(_date)}',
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
          child: const Text('บันทึก'),
        ),
      ],
    );
  }
}
