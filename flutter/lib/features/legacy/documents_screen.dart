import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/people.dart';
import '../../data/models/wishes.dart';

const fileStatusLabels = {
  'reference_only': 'ข้อมูลอ้างอิงเท่านั้น',
  'mock_attachment': 'ไฟล์จำลอง (DEMO)',
};

class DocumentsScreen extends ConsumerWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final pid = user.patientId!;
    final docs = ref.watch(documentsProvider(pid));
    final isPatient = user.role == UserRole.patient;

    return DemoScaffold(
      title: 'คลังเอกสาร',
      floatingActionButton: isPatient
          ? FloatingActionButton.extended(
              key: const Key('add-document'),
              onPressed: () => showAddDocumentSheet(context, ref, pid),
              icon: const Icon(Icons.add),
              label: const Text('เพิ่มข้อมูลเอกสาร'),
            )
          : null,
      children: [
        InfoBanner(
          isPatient
              ? 'บันทึกเฉพาะข้อมูลอ้างอิง (metadata) การอัปโหลดไฟล์จริงต้องรอระบบหลังบ้าน '
                    'กรุณาอย่าใส่เอกสารจริงในต้นแบบนี้'
              : 'แสดงเฉพาะเอกสารในหมวดที่ผู้ป่วยแบ่งปันกับคุณ',
        ),
        AsyncBody(
          value: docs,
          builder: (list) => list.isEmpty
              ? const EmptyState(
                  'ยังไม่มีเอกสารที่คุณเข้าถึงได้',
                  icon: Icons.folder_off_outlined,
                )
              : Column(
                  children: [
                    for (final d in list)
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.description_outlined),
                          title: Text(d.title),
                          subtitle: Text(
                            [
                              d.type.labelTh,
                              'สถานะไฟล์: ${fileStatusLabels[d.fileStatus] ?? d.fileStatus}',
                              'หมวดสิทธิ์: ${d.type.scope.labelTh}',
                              if (d.reference != null)
                                'อ้างอิง: ${d.reference}',
                              if (d.contact != null) 'ผู้ติดต่อ: ${d.contact}',
                              if (d.note != null) d.note!,
                              'อัปเดต ${fmtDate(d.updatedAt)}',
                            ].join('\n'),
                          ),
                          isThreeLine: true,
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

Future<void> showAddDocumentSheet(
  BuildContext context,
  WidgetRef ref,
  String pid, {
  DocumentType? fixedType,
}) async {
  final title = TextEditingController();
  final reference = TextEditingController();
  final contact = TextEditingController();
  final note = TextEditingController();
  var type = fixedType ?? DocumentType.other;

  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          MediaQuery.viewInsetsOf(context).bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'เพิ่มข้อมูลเอกสาร (DEMO)',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              if (fixedType == null)
                DropdownButtonFormField<DocumentType>(
                  isExpanded: true,
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'ประเภท'),
                  items: [
                    for (final t in DocumentType.values)
                      DropdownMenuItem(value: t, child: Text(t.labelTh)),
                  ],
                  onChanged: (v) => setState(() => type = v ?? type),
                ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('doc-title'),
                controller: title,
                decoration: const InputDecoration(labelText: 'ชื่อเอกสาร'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: reference,
                decoration: const InputDecoration(
                  labelText: 'อ้างอิง / ที่เก็บ',
                  hintText: 'เช่น เก็บที่สำนักงานทนาย (DEMO)',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: contact,
                decoration: const InputDecoration(
                  labelText: 'ผู้ติดต่อที่เกี่ยวข้อง (ไม่บังคับ)',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: note,
                decoration: const InputDecoration(labelText: 'หมายเหตุ'),
              ),
              const SizedBox(height: 8),
              Text(
                'ผู้ที่เห็นได้: ผู้ที่คุณแบ่งปันหมวด "${type.scope.labelTh}"',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('doc-save'),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('บันทึกข้อมูลอ้างอิง'),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  String? v(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();
  if (ok == true && title.text.trim().isNotEmpty && context.mounted) {
    await runMutation(
      context,
      ref,
      (r) => r.legacy.addDocument(
        DocumentRecord(
          id: '',
          patientId: pid,
          type: type,
          title: title.text.trim(),
          reference: v(reference),
          contact: v(contact),
          note: v(note),
          updatedAt: DateTime.now(),
        ),
      ),
      success: 'บันทึกข้อมูลอ้างอิงแล้ว (ไม่มีการอัปโหลดไฟล์)',
    );
  }
  for (final c in [title, reference, contact, note]) {
    c.dispose();
  }
}
