import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import 'motion.dart';

/// One question on its own screen.
class FlowStep {
  const FlowStep({
    required this.title,
    required this.child,
    this.subtitle,
    this.canContinue = true,
    this.validate,
    this.showNext = true,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  /// False keeps Next disabled until the step has an answer.
  final bool canContinue;

  /// Runs on Next; false stays on the step (e.g. a form with errors).
  final bool Function()? validate;

  /// Off for steps that move on by themselves (a pick) or end in their own
  /// buttons.
  final bool showNext;
}

/// A form split into one decision per screen: a progress bar, the question,
/// and Back / Next. Moving forward slides in from the right, back from the
/// left.
class StepFlow extends StatefulWidget {
  const StepFlow({
    super.key,
    required this.steps,
    required this.finishLabel,
    required this.onFinish,
    this.finishKey,
    this.busy = false,
    this.initialStep = 0,
  });

  final List<FlowStep> steps;
  final String finishLabel;
  final VoidCallback onFinish;
  final Key? finishKey;
  final bool busy;
  final int initialStep;

  static StepFlowState? of(BuildContext context) =>
      context.findAncestorStateOfType<StepFlowState>();

  @override
  State<StepFlow> createState() => StepFlowState();
}

class StepFlowState extends State<StepFlow> {
  late int _index = widget.initialStep.clamp(0, widget.steps.length - 1);
  bool _forward = true;

  int get index => _index;
  bool get _last => _index == widget.steps.length - 1;

  void goTo(int i) {
    final to = i.clamp(0, widget.steps.length - 1);
    if (to == _index) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _forward = to > _index;
      _index = to;
    });
  }

  void next() {
    final step = widget.steps[_index];
    if (!(step.validate?.call() ?? true)) return;
    if (_last) {
      widget.onFinish();
    } else {
      goTo(_index + 1);
    }
  }

  void back() => goTo(_index - 1);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final tr = context.l10n;
    final step = widget.steps[_index];
    final still = reduceMotion(context);
    final total = widget.steps.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  for (var i = 0; i < total; i++) ...[
                    if (i > 0) const SizedBox(width: 4),
                    Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: motionCurve,
                        height: 4,
                        decoration: BoxDecoration(
                          color: i <= _index
                              ? AppColors.accent
                              : AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${_index + 1}/$total',
              key: const Key('flow-count'),
              style: monoStyle(size: 12, color: AppColors.inkMuted),
            ),
          ],
        ),
        const SizedBox(height: 20),
        AnimatedSwitcher(
          duration: Duration(milliseconds: still ? 0 : 320),
          switchInCurve: motionCurve,
          switchOutCurve: Curves.easeIn,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topLeft,
            children: [...previous, ?current],
          ),
          transitionBuilder: (child, animation) {
            final incoming = child.key == ValueKey(_index);
            final dx = (incoming == _forward) ? 0.12 : -0.12;
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(
                  begin: Offset(dx, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: Column(
            key: ValueKey(_index),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(step.title, style: t.headlineSmall),
              if (step.subtitle != null) ...[
                const SizedBox(height: 6),
                Text(
                  step.subtitle!,
                  style: t.bodyMedium?.copyWith(color: AppColors.inkMuted),
                ),
              ],
              const SizedBox(height: 20),
              step.child,
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            if (_index > 0)
              TextButton.icon(
                key: const Key('flow-back'),
                onPressed: widget.busy ? null : back,
                icon: const Icon(Icons.arrow_back, size: 18),
                label: Text(tr.back),
              ),
            const Spacer(),
            if (step.showNext)
              FilledButton(
                key: _last ? widget.finishKey : const Key('flow-next'),
                onPressed: widget.busy || !step.canContinue ? null : next,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_last ? widget.finishLabel : tr.next),
                    if (!_last) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward, size: 18),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Single-choice answers as full-width rows. A pick moves the flow on.
class OptionList extends StatelessWidget {
  const OptionList({
    super.key,
    required this.options,
    required this.selected,
    required this.onPick,
    this.keyPrefix,
    this.advance = true,
  });

  final List<(String id, String label)> options;
  final String? selected;
  final ValueChanged<String> onPick;
  final String? keyPrefix;
  final bool advance;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (id, label) in options)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OptionRow(
              key: keyPrefix == null ? null : Key('$keyPrefix-$id'),
              label: label,
              selected: selected == id,
              onTap: () {
                onPick(id);
                if (!advance) return;
                final flow = StepFlow.of(context);
                Future.delayed(const Duration(milliseconds: 180), () {
                  if (context.mounted) flow?.next();
                });
              },
            ),
          ),
      ],
    );
  }
}

/// A selectable row: label, optional detail and trailing, and a check when
/// chosen.
class OptionRow extends StatelessWidget {
  const OptionRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.detail,
    this.trailing,
  });

  final String label;
  final Widget? detail;
  final Widget? trailing;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Pressable(
      borderRadius: 16,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: motionCurve,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.accentSoft : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: t.titleSmall),
                  if (detail != null) ...[const SizedBox(height: 2), detail!],
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 10), trailing!],
            const SizedBox(width: 10),
            AnimatedScale(
              scale: selected ? 1 : 0,
              duration: const Duration(milliseconds: 220),
              curve: motionCurve,
              child: const Icon(
                Icons.check_circle,
                color: AppColors.accent,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
