import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_session.dart';
import '../../core/format.dart';
import '../../core/queries.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/motion.dart';
import '../../data/models/people.dart';
import '../../theme/app_theme.dart';
import 'wishes_progress.dart';

class WishesHubScreen extends ConsumerWidget {
  const WishesHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pid = ref.watch(currentUserProvider).patientId!;
    final wish = ref.watch(wishProvider(pid));
    final lw = ref.watch(livingWillProvider(pid));
    final funeral = ref.watch(funeralProvider(pid));
    final access = ref.watch(accessProvider(pid));
    final steps = wishesSteps(ref, pid);
    final t = Theme.of(context).textTheme;
    void go(String path) => context.go('/patient/wishes/$path');

    final values = _Tile(
      tileKey: 'values',
      tall: true,
      tinted: true,
      icon: Icons.chat_bubble_outline,
      eyebrow: 'เริ่มที่นี่',
      title: 'สิ่งที่สำคัญกับฉัน',
      body:
          'ตอบคำถามสั้น ๆ 5 ข้อด้วยการพิมพ์ แล้วตรวจทานสรุปภาษาง่ายก่อนยืนยัน',
      status: AsyncBody(
        value: wish,
        builder: (w) => StatusChip(
          w == null
              ? 'ยังไม่เริ่ม'
              : '${w.isConfirmed ? 'ยืนยันแล้ว' : 'ฉบับร่าง'} · v${w.version} · ${fmtDate(w.updatedAt)}',
          color: w?.isConfirmed ?? false
              ? AppColors.accent
              : AppColors.inkMuted,
        ),
      ),
      onTap: () => go('values'),
    );
    final livingWill = _Tile(
      tileKey: 'living-will',
      icon: Icons.description_outlined,
      title: 'Living Will',
      body: 'ความรู้ สถานะ และลิงก์ e-Living Will ทางการ',
      status: AsyncBody(
        value: lw,
        builder: (l) => StatusChip(l.status.labelTh),
      ),
      onTap: () => go('living-will'),
    );
    final funeralTile = _Tile(
      tileKey: 'funeral',
      icon: Icons.local_florist_outlined,
      title: 'ความประสงค์งานศพ',
      body: 'รูปแบบพิธี สถานที่ งบประมาณ ผู้ติดต่อ',
      status: AsyncBody(
        value: funeral,
        builder: (f) => StatusChip(
          f.isEmpty
              ? 'ยังไม่เริ่ม'
              : (f.status == 'confirmed' ? 'ยืนยันแล้ว' : 'ฉบับร่าง'),
          color: f.status == 'confirmed' ? AppColors.accent : null,
        ),
      ),
      onTap: () => go('funeral'),
    );

    final sharing = Card(
      child: Pressable(
        key: const Key('wishes-contacts'),
        onTap: () => go('contacts'),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              const IconTile(Icons.people_alt_outlined),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ผู้ติดต่อที่ไว้ใจและการแบ่งปัน', style: t.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      'เลือกว่าใครเห็นหมวดไหน ถอนได้ทุกเมื่อ',
                      style: t.bodySmall,
                    ),
                  ],
                ),
              ),
              AsyncBody(
                value: access,
                builder: (list) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final g in list.take(4))
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: _Initial(grant: g),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: AppColors.inkMuted),
            ],
          ),
        ),
      ),
    );

    final records = Card(
      child: Column(
        children: [
          _RecordRow(
            'documents',
            Icons.folder_outlined,
            'คลังเอกสาร',
            'ข้อมูลอ้างอิงเอกสาร ไม่ใช่การอัปโหลดจริง',
            () => go('documents'),
          ),
          const Divider(indent: 18, endIndent: 18),
          _RecordRow(
            'insurance',
            Icons.shield_outlined,
            'ประกัน',
            'รายการกรมธรรม์และผู้ติดต่อ',
            () => go('insurance'),
          ),
          const Divider(indent: 18, endIndent: 18),
          _RecordRow(
            'last-will',
            Icons.gavel_outlined,
            'พินัยกรรม / มรดก',
            'แยกจาก Living Will — ที่เก็บและที่ปรึกษากฎหมาย',
            () => go('last-will'),
          ),
        ],
      ),
    );

    return DemoScaffold(
      title: 'ความประสงค์ของฉัน',
      maxWidth: 1040,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Eyebrow('My Wishes'),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Text(
                'แม้วันที่พูดไม่ได้ ความประสงค์ของคุณจะไม่หายไป',
                style: t.headlineSmall,
              ),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Text(
                'ทุกส่วนเป็นทางเลือก ทำทีละน้อยได้ การบันทึกนี้คือการเก็บความต้องการ ไม่ได้หมายความว่าคุณกำลังจะจากไป',
                style: t.bodyMedium?.copyWith(color: AppColors.inkMuted),
              ),
            ),
            if (steps != null) ...[
              const SizedBox(height: 18),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: WishesProgressBar(steps: steps),
              ),
            ],
          ],
        ),
        LayoutBuilder(
          builder: (context, c) {
            if (c.maxWidth < 760) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  values,
                  const SizedBox(height: 12),
                  livingWill,
                  const SizedBox(height: 12),
                  funeralTile,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: values),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      livingWill,
                      const SizedBox(height: 12),
                      funeralTile,
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        sharing,
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Eyebrow('เอกสารสำหรับครอบครัว'),
        ),
        records,
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.tileKey,
    required this.icon,
    required this.title,
    required this.body,
    required this.status,
    required this.onTap,
    this.eyebrow,
    this.tall = false,
    this.tinted = false,
  });

  final String tileKey;
  final IconData icon;
  final String? eyebrow;
  final String title;
  final String body;
  final Widget status;
  final VoidCallback onTap;
  final bool tall;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: tinted ? AppColors.accentSoft : AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: tinted ? null : Border.all(color: AppColors.border),
      ),
      child: Pressable(
        key: Key('wishes-$tileKey'),
        borderRadius: 24,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(tall ? 24 : 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  IconTile(
                    icon,
                    size: tall ? 44 : 36,
                    color: tinted ? AppColors.accent : AppColors.ink,
                    background: tinted
                        ? AppColors.surface
                        : AppColors.surfaceSunken,
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.arrow_outward,
                    size: 18,
                    color: AppColors.inkMuted,
                  ),
                ],
              ),
              SizedBox(height: tall ? 36 : 16),
              if (eyebrow != null) ...[
                Eyebrow(eyebrow!, color: AppColors.accent),
                const SizedBox(height: 6),
              ],
              Text(title, style: tall ? t.headlineSmall : t.titleMedium),
              const SizedBox(height: 6),
              Text(body, style: t.bodySmall),
              const SizedBox(height: 14),
              status,
            ],
          ),
        ),
      ),
    );
  }
}

class _RecordRow extends StatelessWidget {
  const _RecordRow(
    this.keyName,
    this.icon,
    this.title,
    this.subtitle,
    this.onTap,
  );

  final String keyName;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Pressable(
      key: Key('wishes-$keyName'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            IconTile(icon, size: 32),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.titleSmall),
                  Text(subtitle, style: t.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.inkMuted),
          ],
        ),
      ),
    );
  }
}

/// Contact initial; filled when anything is shared with them.
class _Initial extends StatelessWidget {
  const _Initial({required this.grant});

  final AccessGrant grant;

  @override
  Widget build(BuildContext context) {
    final shared = grant.scopes.isNotEmpty;
    final name = grant.contactName.replaceFirst('คุณ', '');
    return Tooltip(
      message:
          '${grant.contactName}: ${shared ? 'แบ่งปัน ${grant.scopes.length} หมวด' : 'ยังไม่แบ่งปัน'}',
      child: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: shared ? AppColors.accent : AppColors.surface,
          border: Border.all(
            color: shared ? AppColors.accent : AppColors.border,
          ),
        ),
        child: grant.isCareTeam
            ? Icon(
                Icons.medical_services_outlined,
                size: 14,
                color: shared ? Colors.white : AppColors.inkMuted,
              )
            : Text(
                name.isEmpty ? '?' : name.characters.first,
                style: typeStyle(
                  13,
                  600,
                  color: shared ? Colors.white : AppColors.inkMuted,
                ),
              ),
      ),
    );
  }
}
