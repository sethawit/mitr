import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/repositories/repositories.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../config/app_config.dart';
import '../network/api_client.dart';
import '../providers.dart';
import 'motion.dart';
import '../../features/auth/auth_fields.dart';
import '../session/session.dart';
import '../../features/settings/notifications_screen.dart';

/// Standard page: left-aligned app bar and a
/// width-constrained body whose sections cascade in. Screens before sign-in
/// show the language switch in the app bar; after sign-in it lives in
/// Settings.
class PageScaffold extends ConsumerWidget {
  const PageScaffold({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
    this.floatingActionButton,
    this.maxWidth = 760,
    this.showLanguage = false,
    this.planSwitcher = false,
  });

  final String title;
  final List<Widget> children;
  final List<Widget> actions;
  final Widget? floatingActionButton;
  final double maxWidth;
  final bool showLanguage;

  /// A tab's root page: the title says whose plan the tabs show and, for
  /// someone who helps another person, switches it.
  final bool planSwitcher;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final switcher =
        planSwitcher &&
        (ref.watch(accountProvider)?.caringFor.isNotEmpty ?? false);
    return Scaffold(
      appBar: AppBar(
        title: switcher ? const PlanSwitcher() : Text(title),
        actions: [
          ...actions,
          if (showLanguage) const LanguageSwitch(),
          // Top-level pages carry the app-wide actions; a page with a back
          // button keeps the room for its title.
          if (!showLanguage &&
              !(ModalRoute.of(context)?.impliesAppBarDismissal ?? false) &&
              ref.watch(accountProvider) != null) ...[
            const NotificationBell(),
            IconButton(
              key: const Key('profile'),
              tooltip: context.l10n.navProfile,
              visualDensity: VisualDensity.compact,
              onPressed: () => context.go('/settings'),
              icon: const Icon(Icons.account_circle_outlined),
            ),
          ],
          const SizedBox(width: 12),
        ],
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

/// "Mom's plan" with a chevron; opens the list of plans the signed-in
/// person can act on, their own first.
class PlanSwitcher extends ConsumerWidget {
  const PlanSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final person = ref.watch(planPersonProvider);
    final label = person == null ? tr.planMine : tr.planOf(person.shortName);
    return InkWell(
      key: const Key('plan-switcher'),
      borderRadius: BorderRadius.circular(12),
      onTap: () => _pick(context, ref),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 4),
            const Icon(Icons.expand_more),
          ],
        ),
      ),
    );
  }

  Future<void> _pick(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final account = ref.read(accountProvider)!;
    final selected = ref.read(subjectProvider);
    void choose(BuildContext sheet, String? id) {
      ref.read(selectedPersonProvider.notifier).select(id);
      Navigator.pop(sheet);
    }

    Widget row(BuildContext sheet, String key, String label, String? id) =>
        ListTile(
          key: Key(key),
          leading: Icon(
            selected == id ? Icons.check_circle : Icons.circle_outlined,
            color: selected == id ? AppColors.accent : AppColors.inkFaint,
          ),
          title: Text(label),
          onTap: () => choose(sheet, id),
        );

    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                tr.planPick,
                style: Theme.of(sheet).textTheme.titleMedium,
              ),
            ),
            row(sheet, 'plan-mine', tr.planMine, null),
            for (final c in account.caringFor)
              row(sheet, 'plan-${c.personId}', tr.planOf(c.name), c.personId),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// Rows that open other screens, in one card with hairlines between them.
class TileGroup extends StatelessWidget {
  const TileGroup({super.key, required this.children, this.title});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
            child: Text(title!, style: Theme.of(context).textTheme.titleSmall),
          ),
        Material(
          color: AppColors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const Divider(height: 1, indent: 68),
                children[i],
              ],
            ],
          ),
        ),
      ],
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
                  color: Color(0x0F243B35),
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
    this.onClose,
  });

  final String text;
  final IconData icon;
  final Color? color;
  final VoidCallback? onClose;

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
            if (onClose != null)
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close, size: 18),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: onClose,
              ),
          ],
        ),
      ),
    );
  }
}

/// A note to read once: in full until closed, then an info button that
/// brings it back.
class NoteOnce extends ConsumerStatefulWidget {
  const NoteOnce(this.id, this.text, {super.key});

  final String id;
  final String text;

  @override
  ConsumerState<NoteOnce> createState() => _NoteOnceState();
}

class _NoteOnceState extends ConsumerState<NoteOnce> {
  String get _key => 'mitr_note_seen_${widget.id}';
  late bool _open = !(ref.read(prefsProvider).getBool(_key) ?? false);

  @override
  Widget build(BuildContext context) {
    if (_open) {
      return InfoBanner(
        widget.text,
        onClose: () {
          ref.read(prefsProvider).setBool(_key, true);
          setState(() => _open = false);
        },
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: IconButton(
        key: Key('note-${widget.id}'),
        visualDensity: VisualDensity.compact,
        icon: const Icon(Icons.info_outline, color: AppColors.inkMuted),
        tooltip: context.l10n.noteShow,
        onPressed: () => setState(() => _open = true),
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
  const PermissionDeniedView({super.key});

  @override
  Widget build(BuildContext context) =>
      EmptyState(context.l10n.permissionDenied, icon: Icons.lock_outline);
}

/// Renders skeleton / error / permission-denied / data for an [AsyncValue].
class AsyncBody<T> extends ConsumerWidget {
  const AsyncBody({super.key, required this.value, required this.builder});

  final AsyncValue<T> value;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // While data refreshes after a save, keep showing what was there:
    // swapping in a skeleton would throw away state below (e.g. an open
    // payment).
    return value.when(
      skipLoadingOnReload: true,
      data: builder,
      loading: () => const SkeletonList(),
      error: (e, _) {
        if (e is PermissionDeniedException) {
          return const PermissionDeniedView();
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
              Expanded(
                child: Text(
                  context.l10n.loadFailed,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(color: AppColors.danger),
                ),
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
            ],
          ),
        ],
      ),
    );
  }
}

/// Shows [text] now, replacing a message still on screen instead of
/// queueing behind it.
void showMessage(ScaffoldMessengerState? messenger, String text) => messenger
  ?..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

/// Runs a repository write, then refreshes all views. Success feedback is
/// only shown after the save actually completed.
Future<T?> runMutation<T>(
  BuildContext context,
  WidgetRef ref,
  Future<T> Function(AppRepositories repos) action, {
  String? success,
  bool steppedUp = false,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l = context.l10n;
  try {
    final result = await action(ref.read(reposProvider));
    ref.read(refreshProvider.notifier).bump();
    if (success != null) {
      showMessage(messenger, success);
    }
    return result;
  } on ReauthRequiredException {
    if (steppedUp || !context.mounted || !await stepUp(context, ref)) {
      return null;
    }
    if (!context.mounted) return null;
    return runMutation(context, ref, action, success: success, steppedUp: true);
  } on PermissionDeniedException {
    showMessage(messenger, l.permissionDenied);
  } on AuthException catch (e) {
    showMessage(messenger, authErrorText(l, e.code));
  } on ApiException catch (e) {
    if (e.statusCode == 409) {
      // Someone else changed it first; show them what is there now.
      ref.read(refreshProvider.notifier).bump();
      showMessage(messenger, l.changedMeanwhile);
      return null;
    }
    final upload = switch (e.message) {
      'unsupported_file_type' => l.fileTypeUnsupported,
      'file_too_large' => l.fileTooLarge,
      'storage_full' => l.storageFull,
      _ => null,
    };
    if (upload != null) {
      showMessage(messenger, upload);
      return null;
    }
    // The offline demo explains in its own words what it doesn't save.
    showMessage(
      messenger,
      e.statusCode == 423 ? e.message : l.saveFailed(e.message),
    );
  } catch (e) {
    showMessage(messenger, l.saveFailed('$e'));
  }
  return null;
}

/// Asks for the password again and keeps the token it buys for a few
/// minutes. False when the person cancels or the password is wrong.
Future<bool> stepUp(BuildContext context, WidgetRef ref) async {
  final tr = context.l10n;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final password = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(tr.reauthTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr.reauthBody),
          const SizedBox(height: 12),
          PasswordField(
            key: const Key('reauth-password'),
            label: tr.fieldPassword,
            controller: password,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(tr.cancel),
        ),
        FilledButton(
          key: const Key('reauth-confirm'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(tr.reauthConfirm),
        ),
      ],
    ),
  );
  if (ok != true || password.text.isEmpty) return false;
  try {
    final token = await ref.read(reposProvider).auth.reauth(password.text);
    ref.read(stepUpProvider.notifier).set(token);
    return true;
  } on AuthException catch (e) {
    showMessage(messenger, authErrorText(tr, e.code));
  } on ApiException catch (e) {
    showMessage(messenger, tr.saveFailed(e.message));
  }
  return false;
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

/// Label / value pair. Labels sit above values on narrow widths.
/// The Mitr team's phone and LINE, from [AppConfig]; empty ones are left out.
class TeamContact extends ConsumerWidget {
  const TeamContact({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final c = ref.watch(configProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (c.teamPhone.isNotEmpty)
          KeyValueRow(tr.teamPhoneLabel, c.teamPhone, mono: true),
        if (c.teamLine.isNotEmpty)
          KeyValueRow(tr.teamLineLabel, c.teamLine, mono: true),
      ],
    );
  }
}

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
            // Full width, so a parent column that centres does not move it.
            return SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [labelText, const SizedBox(height: 2), valueText],
              ),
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

String authErrorText(AppLocalizations l, String code) => switch (code) {
  'email_taken' => l.authEmailTaken,
  'wrong_credentials' => l.authWrongCredentials,
  'unknown_email' => l.authUnknownEmail,
  'invalid_invite' => l.authInvalidInvite,
  'wrong_code' => l.authWrongCode,
  'code_expired' => l.authCodeExpired,
  'consent_required' => l.consentRequired,
  _ => l.saveFailed(code),
};

class ShellDestination {
  const ShellDestination(this.label, this.icon, this.path);
  final String Function(AppLocalizations l) label;
  final IconData icon;
  final String path;
}

/// Bottom navigation on phones, navigation rail on wide screens.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.destinations,
    required this.location,
    required this.onSelect,
    required this.child,
  });

  final List<ShellDestination> destinations;
  final String location;
  final ValueChanged<String> onSelect;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Screens outside the tabs (settings, claims) highlight none.
    final found = destinations.indexWhere(
      (d) => location == d.path || location.startsWith('${d.path}/'),
    );
    final index = found < 0 ? null : found;
    void go(int i) => onSelect(destinations[i].path);

    if (MediaQuery.sizeOf(context).width >= 900) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: index,
              onDestinationSelected: go,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    label: Text(d.label(context.l10n)),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }
    final bar = NavigationBar(
      selectedIndex: index ?? 0,
      onDestinationSelected: go,
      destinations: [
        for (final d in destinations)
          NavigationDestination(
            key: Key('nav-${d.path}'),
            icon: Icon(d.icon),
            label: d.label(context.l10n),
          ),
      ],
    );
    return Scaffold(
      body: child,
      // NavigationBar always selects one; draw that one as unselected.
      bottomNavigationBar: index != null
          ? bar
          : NavigationBarTheme(
              data: NavigationBarTheme.of(context).copyWith(
                indicatorColor: Colors.transparent,
                iconTheme: const WidgetStatePropertyAll(
                  IconThemeData(color: AppColors.inkMuted),
                ),
              ),
              child: bar,
            ),
    );
  }
}

/// A whole-card choice: icon, title, one line, and an arrow.
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
    this.tint = AppColors.accentSoft,
    this.iconColor = AppColors.accent,
  });

  final IconData icon;
  final Color tint;
  final Color iconColor;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Pressable(
      borderRadius: 20,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            IconTile(icon, size: 44, color: iconColor, background: tint),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.titleMedium),
                  const SizedBox(height: 2),
                  Text(body, style: t.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward, color: AppColors.inkMuted),
          ],
        ),
      ),
    );
  }
}
