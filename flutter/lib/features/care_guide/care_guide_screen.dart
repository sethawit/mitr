import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/demo/demo_session.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../data/models/care.dart';
import '../../data/models/people.dart';

class CareGuideScreen extends ConsumerStatefulWidget {
  const CareGuideScreen({super.key});

  @override
  ConsumerState<CareGuideScreen> createState() => _CareGuideScreenState();
}

class _CareGuideScreenState extends ConsumerState<CareGuideScreen> {
  final _search = TextEditingController();
  final _question = TextEditingController();
  String? _category;
  GuideAnswer? _answer;
  bool _asking = false;

  @override
  void dispose() {
    _search.dispose();
    _question.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    if (_question.text.trim().isEmpty) return;
    setState(() => _asking = true);
    final a = await runMutation(
      context,
      ref,
      (r) => r.care.askQuestion(_question.text.trim()),
    );
    if (!mounted) return;
    setState(() {
      _asking = false;
      _answer = a;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final guides = ref.watch(guidesProvider);
    final q = _search.text.trim().toLowerCase();

    return DemoScaffold(
      title: 'คู่มือดูแลตัวเอง',
      children: [
        const InfoBanner(
          'เนื้อหาเพื่อการศึกษา ไม่ใช่คำแนะนำทางการแพทย์เฉพาะบุคคล '
          '(Education, not individualized medical advice)',
        ),
        SectionCard(
          title: 'ถามคำถาม (พิมพ์)',
          icon: Icons.help_outline,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const Key('guide-question'),
                controller: _question,
                decoration: const InputDecoration(
                  hintText: 'เช่น มีไข้ต้องทำอย่างไร',
                ),
                onSubmitted: (_) => _ask(),
              ),
              const SizedBox(height: 8),
              FilledButton(
                key: const Key('guide-ask'),
                onPressed: _asking ? null : _ask,
                child: Text(_asking ? 'กำลังค้นหา…' : 'ถาม'),
              ),
              if (_answer != null) ...[
                const SizedBox(height: 12),
                Container(
                  key: const Key('guide-answer'),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_answer!.text),
                      const SizedBox(height: 8),
                      Text(
                        _answer!.isFallback
                            ? 'ไม่มีแหล่งอ้างอิงที่ตรงกัน'
                            : 'แหล่งที่มา: บทความ "${_answer!.sourceTitle}" ในคู่มือนี้',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        TextField(
          key: const Key('guide-search'),
          controller: _search,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'ค้นหาบทความ',
          ),
          onChanged: (_) => setState(() {}),
        ),
        AsyncBody(
          value: guides,
          builder: (all) {
            final cats = all.map((a) => a.category).toSet().toList();
            final list = all.where((a) {
              if (_category != null && a.category != _category) return false;
              if (q.isEmpty) return true;
              return a.title.toLowerCase().contains(q) ||
                  a.body.toLowerCase().contains(q) ||
                  a.keywords.any((k) => k.toLowerCase().contains(q));
            }).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('ทั้งหมด'),
                      selected: _category == null,
                      onSelected: (_) => setState(() => _category = null),
                    ),
                    for (final c in cats)
                      ChoiceChip(
                        label: Text(c),
                        selected: _category == c,
                        onSelected: (_) => setState(() => _category = c),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (list.isEmpty) const EmptyState('ไม่พบบทความ'),
                for (final a in list)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ExpansionTile(
                      key: Key('article-${a.id}'),
                      title: Text(a.title),
                      subtitle: Text(a.category),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(a.body),
                        const SizedBox(height: 8),
                        Text(
                          'แหล่งที่มา: ${a.source}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (a.link != null)
                          TextButton.icon(
                            onPressed: () => launchUrl(
                              Uri.parse(a.link!),
                              mode: LaunchMode.externalApplication,
                            ),
                            icon: const Icon(Icons.open_in_new),
                            label: Text(a.link!),
                          ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
        if (user.role == UserRole.caregiver)
          _FamilyContacts(patientId: user.patientId!),
      ],
    );
  }
}

class _FamilyContacts extends ConsumerWidget {
  const _FamilyContacts({required this.patientId});

  final String patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = ref.watch(accessProvider(patientId));
    return SectionCard(
      title: 'ผู้ติดต่อในครอบครัว',
      icon: Icons.contacts_outlined,
      child: AsyncBody(
        value: access,
        builder: (list) => Column(
          children: [
            for (final g in list.where((g) => !g.isCareTeam))
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person_outline),
                title: Text('${g.contactName} • ${g.relation}'),
                subtitle: Text(g.phone ?? '—'),
              ),
          ],
        ),
      ),
    );
  }
}
