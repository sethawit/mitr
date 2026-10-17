import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/mock/seed.dart';
import '../../data/models/people.dart';
import '../../data/repositories/repositories.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../config/app_config.dart';
import '../demo/demo_session.dart';
import '../network/api_client.dart';
import '../providers.dart';
import 'motion.dart';

/// Standard page: left-aligned app bar with the DEMO role switcher, mode
/// strip, and a width-constrained body whose sections cascade in.
class DemoScaffold extends ConsumerWidget {
  const DemoScaffold({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
    this.floatingActionButton,
    this.maxWidth = 760,
  });

  final String title;
  final List<Widget> children;
  final List<Widget> actions;
  final Widget? floatingActionButton;
  final double maxWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          ...actions,
          const LanguageSwitch(),
          const SizedBox(width: 8),
          const RoleSwitchButton(),
          const SizedBox(width: 12),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(28),
          child: ModeBanner(),
        ),
      ),
      floatingActionButton: floatingActionButton,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 112),
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    Reveal(index: i, child: children[i]),
                    const SizedBox(height: 14),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Slim strip stating that everything is fictional, and which data source
/// is live.
class ModeBanner extends ConsumerWidget {
  const ModeBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mock = ref.watch(apiModeProvider) == ApiMode.mock;
    return Container(
      height: 28,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: AppColors.demoSoft,
        border: Border(top: BorderSide(color: Color(0x14B47A26))),
      ),
      child: Row(
        children: [
          Text(
            'DEMO',
            style: monoStyle(size: 11, color: AppColors.demo, weight: 500),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              mock
                  ? context.l10n.modeBannerMock
                  : context.l10n.modeBannerRemote,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: AppColors.demo),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact TH | EN toggle. Persists via [localeProvider].
class LanguageSwitch extends ConsumerWidget {
  const LanguageSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(localeProvider).languageCode;
    Widget option(String code, String label) {
      final selected = current == code;
      return Pressable(
        key: Key('lang-$code'),
        borderRadius: 999,
        onTap: () => ref.read(localeProvider.notifier).set(code),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: motionCurve,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? AppColors.ink : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: monoStyle(
              size: 12,
              weight: 500,
              color: selected ? AppColors.heroInk : AppColors.inkMuted,
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: context.l10n.languageLabel,
      child: Container(
        key: const Key('lang-switch'),
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [option('th', 'TH'), option('en', 'EN')],
        ),
      ),
    );
  }
}

class RoleSwitchButton extends ConsumerWidget {
  const RoleSwitchButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider).user;
    return Pressable(
      key: const Key('role-switcher'),
      borderRadius: 999,
      onTap: () => showRoleSwitcher(context, ref),
      child: Container(
        padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BreathingDot(),
            const SizedBox(width: 4),
            // Longer English role names must not push the app bar past
            // phone width.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 96),
              child: Text(
                user?.role.label(context.l10n) ?? context.l10n.chooseRole,
                style: Theme.of(context).textTheme.labelMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.unfold_more, size: 16, color: AppColors.inkMuted),
          ],
        ),
      ),
    );
  }
}

Future<void> showRoleSwitcher(BuildContext context, WidgetRef ref) async {
  final current = ref.read(sessionProvider).user?.role;
  final role = await showModalBottomSheet<UserRole>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        children: [
          Text(
            context.l10n.switchRoleTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.switchRoleDisclaimer,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          for (final u in demoUsers)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Pressable(
                key: Key('switch-${u.role.name}'),
                borderRadius: 16,
                onTap: () => Navigator.pop(context, u.role),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: u.role == current
                          ? AppColors.accent
                          : AppColors.border,
                    ),
                    color: u.role == current
                        ? AppColors.accentSoft
                        : AppColors.surface,
                  ),
                  child: Row(
                    children: [
                      IconTile(roleIcon(u.role)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              u.role.label(context.l10n),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              '${u.name} • ${personaSubtitle(context.l10n, u.role)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
  if (role == null || !context.mounted) return;
  final router = GoRouter.of(context);
  ref.read(sessionProvider.notifier).switchRole(role);
  router.go(homeRouteFor(role));
}

IconData roleIcon(UserRole r) => switch (r) {
  UserRole.patient => Icons.favorite_outline,
  UserRole.caregiver => Icons.family_restroom,
  UserRole.clinician => Icons.medical_services_outlined,
  UserRole.organizer => Icons.local_florist_outlined,
  UserRole.admin => Icons.tune,
};

/// Small rounded icon well used in headers and list rows.
class IconTile extends StatelessWidget {
  const IconTile(
    this.icon, {
    super.key,
    this.color,
    this.background,
    this.size = 36,
  });

  final IconData icon;
  final Color? color;
  final Color? background;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background ?? AppColors.surfaceSunken,
      borderRadius: BorderRadius.circular(size * 0.32),
    ),
    child: Icon(icon, size: size * 0.52, color: color ?? AppColors.ink),
  );
}

/// Uppercase tracking label above a heading.
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  /// Tracking breaks Thai stacked vowels/tone marks, so only Latin-only
  /// labels get uppercase + letter spacing.
  static final _latinOnly = RegExp(r'^[\x00-\x7F·]*$');

  @override
  Widget build(BuildContext context) {
    final latin = _latinOnly.hasMatch(text);
    final base = Theme.of(context).textTheme.labelSmall;
    return Text(
      latin ? text.toUpperCase() : text,
      style: latin
          ? base?.copyWith(color: color)
          : base?.copyWith(color: color, letterSpacing: 0, fontSize: 12.5),
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.trailing,
    this.color,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final IconData? icon;
  final Widget? trailing;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final tinted = color != null && color != AppColors.surface;
    // Material (not a decorated Container) so ListTiles inside keep their
    // ink and background.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: tinted
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0A2B2620),
                  blurRadius: 24,
                  offset: Offset(0, 10),
                  spreadRadius: -12,
                ),
              ],
      ),
      child: Material(
        color: color ?? AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: tinted
              ? BorderSide.none
              : const BorderSide(color: AppColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (icon != null) ...[
                    IconTile(
                      icon!,
                      size: 32,
                      color: tinted ? AppColors.accent : AppColors.ink,
                      background: tinted
                          ? AppColors.surface
                          : AppColors.surfaceSunken,
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: icon == null ? 0 : 5),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: t.titleMedium),
                          if (subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(subtitle!, style: t.bodySmall),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 200),
                      child: trailing!,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.label, {super.key, this.color, this.mono = false});

  final String label;
  final Color? color;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.inkMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(shape: BoxShape.circle, color: c),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: mono
                  ? monoStyle(size: 12, color: c, weight: 500)
                  : typeStyle(12.5, 600, color: c, height: 1.2),
            ),
          ),
        ],
      ),
    );
  }
}

/// Inline notice with a left rule instead of a boxed border.
class InfoBanner extends StatelessWidget {
  const InfoBanner(
    this.text, {
    super.key,
    this.icon = Icons.info_outline,
    this.color,
  });

  final String text;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.inkMuted;
    return Container(
      decoration: BoxDecoration(
        color: c == AppColors.inkMuted
            ? AppColors.surfaceSunken
            : c.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 3,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: c,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Icon(icon, color: c, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 11, 14, 12),
                child: Text(
                  text,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.ink),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState(this.message, {super.key, this.icon = Icons.inbox_outlined});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final lines = message.split('\n');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(icon, color: AppColors.inkMuted),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lines.first,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                if (lines.length > 1) ...[
                  const SizedBox(height: 4),
                  Text(
                    lines.skip(1).join('\n'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PermissionDeniedView extends StatelessWidget {
  const PermissionDeniedView({super.key, this.scope});

  final ShareScope? scope;

  @override
  Widget build(BuildContext context) => EmptyState(
    scope == null
        ? context.l10n.permissionDeniedGeneric
        : '${context.l10n.permissionDeniedScope(scope!.label(context.l10n))}\n'
              '${context.l10n.permissionNotInherited}',
    icon: Icons.lock_outline,
  );
}

/// Renders skeleton / error / permission-denied / data for an [AsyncValue].
class AsyncBody<T> extends ConsumerWidget {
  const AsyncBody({super.key, required this.value, required this.builder});

  final AsyncValue<T> value;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return value.when(
      data: builder,
      loading: () => const SkeletonList(),
      error: (e, _) {
        if (e is PermissionDeniedException) {
          return PermissionDeniedView(scope: e.scope);
        }
        return ErrorPanel(error: e);
      },
    );
  }
}

class ErrorPanel extends ConsumerWidget {
  const ErrorPanel({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remote = ref.watch(apiModeProvider) == ApiMode.remote;
    final message = error is ApiException
        ? (error as ApiException).message
        : '$error';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.cloud_off, color: AppColors.danger, size: 20),
              const SizedBox(width: 8),
              Text(
                context.l10n.loadFailed,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(color: AppColors.danger),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(message, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => ref.read(refreshProvider.notifier).bump(),
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(context.l10n.retry),
              ),
              if (remote)
                FilledButton(
                  onPressed: () =>
                      ref.read(apiModeProvider.notifier).set(ApiMode.mock),
                  child: Text(context.l10n.switchToMock),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Runs a repository write, then refreshes all views. Success feedback is
/// only shown after the save actually completed.
Future<T?> runMutation<T>(
  BuildContext context,
  WidgetRef ref,
  Future<T> Function(AppRepositories repos) action, {
  String? success,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l = context.l10n;
  try {
    final result = await action(ref.read(reposProvider));
    ref.read(refreshProvider.notifier).bump();
    if (success != null) {
      messenger?.showSnackBar(SnackBar(content: Text(success)));
    }
    return result;
  } on PermissionDeniedException catch (e) {
    messenger?.showSnackBar(
      SnackBar(content: Text(l.noPermission(e.scope?.label(l) ?? l.thisRole))),
    );
  } on ApiException catch (e) {
    messenger?.showSnackBar(SnackBar(content: Text(l.saveFailed(e.message))));
  } catch (e) {
    messenger?.showSnackBar(SnackBar(content: Text(l.saveFailed('$e'))));
  }
  return null;
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  String? confirm,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          key: const Key('confirm-dialog-ok'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirm ?? context.l10n.confirm),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Read-only "Demo only / Not connected" explanation for actions we do not
/// implement, instead of a dead button or fake success.
Future<void> showNotConnected(BuildContext context, String what) =>
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Demo only / Not connected'),
        content: Text(context.l10n.notConnectedBody(what)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.understood),
          ),
        ],
      ),
    );

/// Label / value pair. Labels sit above values on narrow widths.
class KeyValueRow extends StatelessWidget {
  const KeyValueRow(this.label, this.value, {super.key, this.mono = false});

  final String label;
  final String? value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final v = value == null || value!.isEmpty ? '—' : value!;
    final valueText = Text(v, style: mono ? monoStyle(size: 14) : t.bodyMedium);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: LayoutBuilder(
        builder: (context, c) {
          final labelText = Text(label, style: t.bodySmall);
          if (c.maxWidth < 360) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [labelText, const SizedBox(height: 2), valueText],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 150, child: labelText),
              Expanded(child: valueText),
            ],
          );
        },
      ),
    );
  }
}

/// 7 / 30 / 90-day selector shared by symptom and clinician timelines.
class RangeSelector extends StatelessWidget {
  const RangeSelector({super.key, required this.days, required this.onChanged});

  final int days;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: SegmentedButton<int>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(value: 7, label: Text(context.l10n.daysN('7'))),
        ButtonSegment(value: 30, label: Text(context.l10n.daysN('30'))),
        ButtonSegment(value: 90, label: Text(context.l10n.daysN('90'))),
      ],
      selected: {days},
      onSelectionChanged: (s) => onChanged(s.first),
    ),
  );
}

const demoPatientId = DemoIds.patient;
