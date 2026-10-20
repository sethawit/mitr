import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../data/models/account.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../auth/auth_fields.dart';

final consentsProvider = FutureProvider<List<Consent>>((ref) {
  ref.watch(refreshProvider);
  return ref.watch(reposProvider).auth.consents();
});

String consentLabel(AppLocalizations tr, String kind) => switch (kind) {
  'terms' => tr.consentKindTerms,
  'privacy' => tr.consentKindPrivacy,
  'marketing' => tr.consentKindMarketing,
  _ => tr.consentKindPartners,
};

/// What you agreed to, your data, and your sessions.
class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final account = ref.watch(accountProvider)!;
    return PageScaffold(
      title: tr.privacyTitle,
      children: [
        if (!account.emailVerified) const VerifyEmailCard(),
        SectionCard(
          key: const Key('consents'),
          title: tr.consentsTitle,
          icon: Icons.verified_user_outlined,
          subtitle: tr.consentsBody,
          child: AsyncBody(
            value: ref.watch(consentsProvider),
            builder: (list) => Column(
              children: [
                for (final c in list)
                  SwitchListTile(
                    key: Key('consent-${c.kind}'),
                    contentPadding: EdgeInsets.zero,
                    value: c.granted,
                    title: Text(consentLabel(tr, c.kind)),
                    subtitle: Text(
                      c.required
                          ? tr.consentRequiredNote
                          : tr.consentOptionalNote,
                    ),
                    onChanged: c.required
                        ? null
                        : (v) => runMutation(
                            context,
                            ref,
                            (r) => r.auth.setConsent(c.kind, v),
                          ),
                  ),
              ],
            ),
          ),
        ),
        SectionCard(
          title: tr.yourDataTitle,
          icon: Icons.download_outlined,
          subtitle: tr.yourDataBody,
          child: Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              key: const Key('export-data'),
              onPressed: () async {
                final json = await runMutation(
                  context,
                  ref,
                  (r) => r.auth.exportData(),
                );
                if (json == null) return;
                await FilePicker.saveFile(
                  fileName: 'mitr-data.json',
                  bytes: Uint8List.fromList(utf8.encode(json)),
                );
              },
              icon: const Icon(Icons.file_download_outlined),
              label: Text(tr.exportData),
            ),
          ),
        ),
        SectionCard(
          title: tr.sessionsTitle,
          icon: Icons.devices_outlined,
          subtitle: tr.sessionsBody,
          child: Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              key: const Key('sign-out-everywhere'),
              onPressed: () async {
                final ok = await confirmDialog(
                  context,
                  title: tr.signOutEverywhere,
                  body: tr.signOutEverywhereBody,
                  confirm: tr.signOutEverywhere,
                );
                if (!ok || !context.mounted) return;
                await runMutation(
                  context,
                  ref,
                  (r) => r.auth.signOutEverywhere(),
                );
                ref.read(sessionProvider.notifier).signOut();
              },
              icon: const Icon(Icons.logout),
              label: Text(tr.signOutEverywhere),
            ),
          ),
        ),
        SectionCard(
          title: tr.deleteAccountTitle,
          icon: Icons.delete_forever_outlined,
          color: AppColors.dangerSoft,
          subtitle: tr.deleteAccountBody,
          child: Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              key: const Key('delete-account'),
              onPressed: () => _delete(context, ref),
              child: Text(
                tr.deleteAccount,
                style: t.labelLarge?.copyWith(color: AppColors.danger),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final tr = context.l10n;
    final password = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.deleteAccountTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr.deleteAccountConfirm),
            const SizedBox(height: 12),
            PasswordField(
              key: const Key('delete-password'),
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
            key: const Key('delete-confirm'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.deleteAccount),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final done = await runMutation(context, ref, (r) async {
      await r.auth.deleteAccount(password.text);
      return true;
    });
    if (done == true) ref.read(sessionProvider.notifier).signOut();
  }
}

/// Enter the 6-digit code sent at sign-up; or send a new one.
class VerifyEmailCard extends ConsumerStatefulWidget {
  const VerifyEmailCard({super.key});

  @override
  ConsumerState<VerifyEmailCard> createState() => _VerifyEmailCardState();
}

class _VerifyEmailCardState extends ConsumerState<VerifyEmailCard> {
  final _code = TextEditingController();
  final _form = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final account = ref.watch(accountProvider)!;
    return SectionCard(
      key: const Key('verify-email'),
      title: tr.verifyTitle,
      icon: Icons.mark_email_unread_outlined,
      color: AppColors.peachSoft,
      subtitle: tr.verifyBody(account.email),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabeledField(
              key: const Key('verify-code'),
              label: tr.fieldCode,
              controller: _code,
              keyboardType: TextInputType.number,
              validator: codeValidator(tr),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                FilledButton(
                  key: const Key('verify-submit'),
                  onPressed: () async {
                    if (!_form.currentState!.validate()) return;
                    final ok = await runMutation(context, ref, (r) async {
                      await r.auth.verifyEmail(_code.text.trim());
                      return r.auth.me();
                    }, success: tr.verifyDone);
                    if (ok != null) {
                      ref.read(sessionProvider.notifier).refresh(ok);
                    }
                  },
                  child: Text(tr.verifySubmit),
                ),
                TextButton(
                  key: const Key('verify-resend'),
                  onPressed: () => runMutation(
                    context,
                    ref,
                    (r) => r.auth.resendVerification(),
                    success: tr.codeSent,
                  ),
                  child: Text(tr.resendCode),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown when terms or privacy were never (or no longer) agreed.
class ConsentGateScreen extends ConsumerStatefulWidget {
  const ConsentGateScreen({super.key});

  @override
  ConsumerState<ConsentGateScreen> createState() => _ConsentGateScreenState();
}

class _ConsentGateScreenState extends ConsumerState<ConsentGateScreen> {
  bool _agree = false;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    return PageScaffold(
      title: tr.consentsTitle,
      showLanguage: true,
      children: [
        Text(tr.consentGateBody, style: Theme.of(context).textTheme.bodyLarge),
        CheckboxListTile(
          key: const Key('gate-agree'),
          value: _agree,
          onChanged: (v) => setState(() => _agree = v ?? false),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(tr.consentTerms),
          subtitle: Text(tr.consentTermsBody),
        ),
        Wrap(
          spacing: 8,
          children: [
            FilledButton(
              key: const Key('gate-continue'),
              onPressed: !_agree
                  ? null
                  : () async {
                      final me = await runMutation(context, ref, (r) async {
                        await r.auth.setConsent('terms', true);
                        await r.auth.setConsent('privacy', true);
                        return r.auth.me();
                      });
                      if (me != null) {
                        ref.read(sessionProvider.notifier).refresh(me);
                      }
                    },
              child: Text(tr.continueLabel),
            ),
            TextButton(
              onPressed: () {
                ref.read(sessionProvider.notifier).signOut();
                context.go('/welcome');
              },
              child: Text(tr.signOut),
            ),
          ],
        ),
      ],
    );
  }
}
