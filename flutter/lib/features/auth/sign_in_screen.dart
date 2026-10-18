import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../data/mock/seed.dart';
import '../../data/repositories/repositories.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import 'auth_fields.dart';
import 'plan_below.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final tr = context.l10n;
    // The router leaves this screen as soon as the session is set, so the
    // plan save below runs on the container, not this widget.
    final container = ProviderScope.containerOf(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final session = await ref
          .read(reposProvider)
          .auth
          .signIn(_email.text, _password.text);
      final draft = ref.read(draftProvider);
      ref.read(sessionProvider.notifier).signIn(session);
      if (draft.planReady && session.account.isPatient) {
        // A plan made just now replaces the one saved before.
        await container.read(reposProvider).plan.savePlan(draft.answers);
        container.read(refreshProvider.notifier).bump();
        showMessage(messenger, tr.planUpdatedOnSignIn);
      }
      container.read(draftProvider.notifier).clear();
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = authErrorText(tr, e.code));
    } catch (e) {
      if (mounted) setState(() => _error = tr.saveFailed('$e'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    void fill(String email) {
      _email.text = email;
      _password.text = DemoLogins.password;
    }

    return DemoScaffold(
      title: tr.signInTitle,
      showLanguage: true,
      children: [
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LabeledField(
                  key: const Key('si-email'),
                  label: tr.fieldEmail,
                  controller: _email,
                  validator: emailValidator(tr),
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                ),
                const SizedBox(height: 14),
                PasswordField(
                  key: const Key('si-password'),
                  label: tr.fieldPassword,
                  controller: _password,
                  validator: requiredValidator(tr),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error!,
                    key: const Key('si-error'),
                    style: t.bodySmall?.copyWith(color: AppColors.danger),
                  ),
                ],
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      key: const Key('si-submit'),
                      onPressed: _busy ? null : _submit,
                      child: Text(tr.signIn),
                    ),
                    TextButton(
                      key: const Key('to-forgot'),
                      onPressed: () => context.go('/forgot'),
                      child: Text(tr.forgotPassword),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(tr.noAccount),
            TextButton(
              key: const Key('to-welcome'),
              onPressed: () => context.go(
                ref.read(draftProvider).planReady ? '/signup' : '/welcome',
              ),
              child: Text(tr.signUp),
            ),
          ],
        ),
        SectionCard(
          title: tr.demoLoginsTitle,
          icon: Icons.science_outlined,
          color: AppColors.demoSoft,
          subtitle: tr.demoLoginsBody(DemoLogins.password),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                key: const Key('demo-fill-patient'),
                onPressed: () => fill(DemoLogins.patientEmail),
                child: Text(tr.demoFillPatient),
              ),
              OutlinedButton(
                key: const Key('demo-fill-mali'),
                onPressed: () => fill(DemoLogins.maliEmail),
                child: Text(tr.demoFillMali),
              ),
              OutlinedButton(
                key: const Key('demo-fill-family'),
                onPressed: () => fill(DemoLogins.familyEmail),
                child: Text(tr.demoFillFamily),
              ),
            ],
          ),
        ),
        const PlanBelow(),
      ],
    );
  }
}
