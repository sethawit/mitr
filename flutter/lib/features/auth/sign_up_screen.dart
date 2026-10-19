import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/session/session.dart';
import '../../core/widgets/common.dart';
import '../../data/models/account.dart';
import '../../data/repositories/repositories.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import 'auth_fields.dart';
import 'plan_below.dart';

/// Email + password + a security question. A patient keeps the plan from
/// onboarding; a family member ([family]) first enters their invitation code.
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key, this.family = false});

  final bool family;

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _answer = TextEditingController();
  final _org = TextEditingController();
  SecurityQuestion _question = SecurityQuestion.careMost;
  InviteInfo? _invite;
  String? _codeError;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_code, _name, _email, _password, _confirm, _answer]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _checkCode() async {
    final tr = context.l10n;
    setState(() {
      _busy = true;
      _codeError = null;
    });
    try {
      final info = await ref.read(reposProvider).auth.checkInvite(_code.text);
      _name.text = info.name;
      setState(() => _invite = info);
    } on AuthException catch (e) {
      setState(() => _codeError = authErrorText(tr, e.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final draft = ref.read(draftProvider);
    setState(() => _busy = true);
    final session = await runMutation(
      context,
      ref,
      (r) => r.auth.signUp(
        SignUpRequest(
          email: _email.text,
          password: _password.text,
          name: _name.text,
          question: _question,
          answer: _answer.text,
          inviteCode: _invite?.code,
          orgCode: _org.text.trim().isEmpty
              ? null
              : _org.text.trim().toUpperCase(),
          planAnswers: widget.family
              ? const []
              : draft.answers.map((a) => a.toJson()).toList(),
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (session == null) return;
    ref.read(draftProvider.notifier).clear();
    ref.read(sessionProvider.notifier).signIn(session);
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final planReady = ref.watch(draftProvider.select((d) => d.planReady));

    final needsPlan = !widget.family && !planReady;
    final needsCode = widget.family && _invite == null;

    return PageScaffold(
      title: widget.family ? tr.titleJoin : tr.signUp,
      showLanguage: true,
      children: [
        Text(
          widget.family ? tr.joinTitle : tr.signUpTitle,
          style: t.headlineSmall,
        ),
        Text(
          widget.family ? tr.joinIntro : tr.signUpIntro,
          style: t.bodyMedium?.copyWith(color: AppColors.inkMuted),
        ),
        if (needsPlan)
          SectionCard(
            title: tr.signUpNeedsPlanTitle,
            icon: Icons.checklist,
            subtitle: tr.signUpNeedsPlanBody,
            child: Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                onPressed: () => context.go('/intro'),
                child: Text(tr.startQuestions),
              ),
            ),
          )
        else if (needsCode)
          _codeCard(tr)
        else
          _formCard(tr),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(tr.haveAccount),
            TextButton(
              key: const Key('to-signin'),
              onPressed: () => context.go('/signin'),
              child: Text(tr.signIn),
            ),
          ],
        ),
        if (!widget.family) const PlanBelow(),
      ],
    );
  }

  Widget _codeCard(AppLocalizations tr) => SectionCard(
    title: tr.inviteCodeTitle,
    icon: Icons.vpn_key_outlined,
    subtitle: tr.inviteCodeHelp,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('invite-code'),
          controller: _code,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            hintText: 'MITR-XXXX',
            errorText: _codeError,
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton(
            key: const Key('invite-check'),
            onPressed: _busy ? null : _checkCode,
            child: Text(tr.inviteCheck),
          ),
        ),
      ],
    ),
  );

  Widget _formCard(AppLocalizations tr) => Form(
    key: _form,
    child: AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_invite case final invite?) ...[
            InfoBanner(
              tr.inviteJoining(invite.patientName, invite.relation),
              icon: Icons.family_restroom,
              color: AppColors.accent,
            ),
            const SizedBox(height: 14),
          ],
          LabeledField(
            key: const Key('su-name'),
            label: tr.fieldName,
            controller: _name,
            validator: requiredValidator(tr),
            autofillHints: const [AutofillHints.name],
          ),
          const SizedBox(height: 14),
          LabeledField(
            key: const Key('su-email'),
            label: tr.fieldEmail,
            controller: _email,
            validator: emailValidator(tr),
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
          ),
          const SizedBox(height: 14),
          PasswordField(
            key: const Key('su-password'),
            label: tr.fieldPassword,
            controller: _password,
            validator: newPasswordValidator(tr),
          ),
          const SizedBox(height: 14),
          PasswordField(
            key: const Key('su-confirm'),
            label: tr.fieldConfirmPassword,
            controller: _confirm,
            validator: confirmValidator(tr, _password),
          ),
          const SizedBox(height: 20),
          Text(tr.securityTitle, style: Theme.of(context).textTheme.titleSmall),
          Text(tr.securityHelp, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 10),
          DropdownButtonFormField<SecurityQuestion>(
            key: const Key('su-question'),
            initialValue: _question,
            isExpanded: true,
            items: [
              for (final q in SecurityQuestion.values)
                DropdownMenuItem(value: q, child: Text(q.label(tr))),
            ],
            onChanged: (q) => setState(() => _question = q ?? _question),
          ),
          const SizedBox(height: 14),
          LabeledField(
            key: const Key('su-answer'),
            label: tr.fieldAnswer,
            controller: _answer,
            validator: requiredValidator(tr),
          ),
          if (!widget.family) ...[
            const SizedBox(height: 14),
            LabeledField(
              key: const Key('su-org'),
              label: tr.fieldOrgCode,
              controller: _org,
            ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                tr.fieldOrgCodeHelp,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            key: const Key('su-submit'),
            onPressed: _busy ? null : _submit,
            child: Text(widget.family ? tr.joinSubmit : tr.signUpSubmit),
          ),
        ],
      ),
    ),
  );
}
