import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/queries.dart';
import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../data/models/care.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// A private page to remember them. The patient or coordinator may publish
/// it after the passing is verified; anyone with access adds memories.
class MemorialScreen extends ConsumerWidget {
  const MemorialScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    return PageScaffold(
      title: tr.memorialTitle,
      children: [
        AsyncBody(
          value: ref.watch(memorialProvider),
          builder: (m) => _MemorialBody(
            key: ValueKey('${m.slug}-${m.published}'),
            memorial: m,
          ),
        ),
      ],
    );
  }
}

class _MemorialBody extends ConsumerStatefulWidget {
  const _MemorialBody({super.key, required this.memorial});

  final Memorial memorial;

  @override
  ConsumerState<_MemorialBody> createState() => _MemorialBodyState();
}

class _MemorialBodyState extends ConsumerState<_MemorialBody> {
  late final _title = TextEditingController(text: widget.memorial.title);
  late final _story = TextEditingController(text: widget.memorial.story);
  final _memory = TextEditingController();

  bool get _manages {
    final account = ref.watch(accountProvider);
    if (account?.isPatient ?? false) return true;
    return ref.watch(familyViewProvider).value?.isCoordinator ?? false;
  }

  bool get _verified {
    final account = ref.watch(accountProvider);
    if (account?.isPatient ?? false) return false;
    return ref.watch(familyViewProvider).value?.passingStatus == 'verified';
  }

  Future<void> _save(bool publish) async {
    final tr = context.l10n;
    await runMutation(
      context,
      ref,
      (r) =>
          r.care.saveMemorial(_title.text.trim(), _story.text.trim(), publish),
      success: publish ? tr.memorialPublished : tr.saved,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final m = widget.memorial;
    final config = ref.watch(configProvider);
    final link = '${config.memorialBaseUrl}${m.slug}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          tr.memorialIntro,
          style: t.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        const SizedBox(height: 14),
        if (_manages)
          SectionCard(
            title: tr.memorialPage,
            icon: Icons.local_florist_outlined,
            trailing: StatusChip(
              m.published ? tr.memorialPublic : tr.memorialPrivate,
              color: m.published ? AppColors.accent : AppColors.peachDeep,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const Key('memorial-title'),
                  controller: _title,
                  decoration: InputDecoration(labelText: tr.memorialName),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('memorial-story'),
                  controller: _story,
                  minLines: 3,
                  maxLines: 10,
                  decoration: InputDecoration(labelText: tr.memorialStory),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      key: const Key('memorial-save'),
                      onPressed: () => _save(m.published),
                      child: Text(tr.save),
                    ),
                    if (!m.published && _verified)
                      FilledButton(
                        key: const Key('memorial-publish'),
                        onPressed: () => _save(true),
                        child: Text(tr.memorialPublish),
                      ),
                    if (m.published)
                      TextButton(
                        onPressed: () => _save(false),
                        child: Text(tr.memorialUnpublish),
                      ),
                  ],
                ),
                if (!m.published && !_verified) ...[
                  const SizedBox(height: 8),
                  Text(tr.memorialPublishLater, style: t.bodySmall),
                ],
                // The demo has no web host for the public page to live on.
                if (m.published && !config.useMock) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SelectableText(link, style: monoStyle(size: 13)),
                      ),
                      IconButton(
                        tooltip: tr.copy,
                        icon: const Icon(Icons.copy, size: 18),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: link));
                          showMessage(ScaffoldMessenger.of(context), tr.copied);
                        },
                      ),
                    ],
                  ),
                ],
              ],
            ),
          )
        else ...[
          Text(m.title, style: t.headlineSmall),
          if (m.story.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(m.story, style: t.bodyMedium),
          ],
        ],
        const SizedBox(height: 14),
        SectionCard(
          title: tr.memoriesTitle,
          icon: Icons.auto_stories_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (m.memories.isEmpty)
                Text(tr.memoriesEmpty, style: t.bodySmall)
              else
                for (final x in m.memories)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(x.text),
                    subtitle: Text('${x.author} · ${fmtDate(x.at)}'),
                  ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('memory-text'),
                controller: _memory,
                minLines: 2,
                maxLines: 6,
                decoration: InputDecoration(hintText: tr.memoryHint),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  key: const Key('memory-add'),
                  onPressed: () async {
                    if (_memory.text.trim().isEmpty) return;
                    await runMutation(
                      context,
                      ref,
                      (r) => r.care.addMemory(_memory.text.trim()),
                    );
                    if (mounted) _memory.clear();
                  },
                  icon: const Icon(Icons.add),
                  label: Text(tr.memoryAdd),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Last messages the patient left for this family member.
class ForYouScreen extends ConsumerWidget {
  const ForYouScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    return PageScaffold(
      title: tr.forYouTitle,
      children: [
        AsyncBody(
          value: ref.watch(messagesForMeProvider),
          builder: (msgs) => msgs.isEmpty
              ? EmptyState(tr.forYouEmpty, icon: Icons.mail_outline)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final ReleasedMessage m in msgs) ...[
                      SectionCard(
                        title: tr.forYouFrom,
                        icon: Icons.favorite_outline,
                        color: AppColors.peachSoft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m.body, style: t.bodyLarge),
                            if (m.releasedAt != null) ...[
                              const SizedBox(height: 8),
                              Text(fmtDate(m.releasedAt), style: t.bodySmall),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}
