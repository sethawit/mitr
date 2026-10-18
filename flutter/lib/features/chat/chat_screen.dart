import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/session/session.dart';
import '../../core/voice/voice_service.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/motion.dart';
import '../../data/models/chat.dart';
import '../../data/models/preparation.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../plan/plan_widgets.dart';

/// Screens a chat card opens once the patient has an account.
const chatActionRoutes = {
  'living_will': '/plan/living-will',
  'therapist': '/plan/therapy',
  'funeral': '/plan/funeral',
  'documents': '/plan/documents',
  'family': '/settings/family',
};

/// The conversation with Mitr. Before sign-up it replaces the onboarding
/// questions; signed in ([signedIn]) it reviews the plan and saves a new one.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, this.signedIn = false});

  final bool signedIn;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  late final AppLifecycleListener _lifecycle;

  /// Picks for a multi-answer question, before Send.
  final _picks = <String>{};
  bool _busy = false;

  /// The e-Living Will site was opened; ask about it on return.
  bool _awayAtLink = false;

  bool _listening = false;
  late final VoiceService _voice;
  static const _speakKey = 'mitr_chat_speak';
  late bool _speak = ref.read(prefsProvider).getBool(_speakKey) ?? false;

  String get _lang => ref.read(localeProvider).languageCode;

  @override
  void initState() {
    super.initState();
    _voice = ref.read(voiceServiceProvider);
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // A message left from the last screen would cover the composer.
      ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
      if (ref.read(draftProvider).chat.isEmpty) {
        _send(const ChatInput.event('start'));
      } else {
        _toBottom();
      }
    });
  }

  @override
  void dispose() {
    _voice.stopListening();
    _voice.stopSpeaking();
    _lifecycle.dispose();
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onResume() {
    if (!_awayAtLink) return;
    _awayAtLink = false;
    _send(const ChatInput.event('returned'));
  }

  Future<void> _send(ChatInput input) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final chat = ref.read(draftProvider).chat;
      final next = await ref.read(reposProvider).chat.send(chat, input);
      ref.read(draftProvider.notifier).setChat(next);
      _picks.clear();
      if (_speak) {
        final said = next.messages
            .skip(chat.messages.length)
            .where((m) => m.from == ChatSender.mitr)
            .map((m) => m.text)
            .join(' ');
        if (said.isNotEmpty) _voice.speak(said, _lang);
      }
    } catch (e) {
      if (mounted) {
        showMessage(
          ScaffoldMessenger.of(context),
          context.l10n.saveFailed('$e'),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
      _toBottom();
    }
  }

  void _sendText() {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    _text.clear();
    _send(ChatInput.text(text));
  }

  Future<void> _toggleMic() async {
    final voice = _voice;
    if (_listening) {
      await voice.stopListening();
      setState(() => _listening = false);
      return;
    }
    if (!await voice.init()) {
      if (mounted) {
        showMessage(
          ScaffoldMessenger.of(context),
          context.l10n.chatVoiceUnavailable,
        );
      }
      return;
    }
    await voice.stopSpeaking();
    setState(() => _listening = true);
    await voice.listen(_lang, (words, done) {
      if (!mounted) return;
      _text.text = words;
      if (done) {
        setState(() => _listening = false);
        // Saying it is sending it: one less tap for someone who is tired.
        _sendText();
      }
    });
  }

  void _toggleSpeak() {
    setState(() => _speak = !_speak);
    ref.read(prefsProvider).setBool(_speakKey, _speak);
    if (!_speak) _voice.stopSpeaking();
  }

  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scroll.hasClients) {
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: Duration(milliseconds: reduceMotion(context) ? 1 : 300),
        curve: motionCurve,
      );
    }
  });

  Future<void> _openCard(String action) async {
    if (action == 'open_e_living_will') {
      _awayAtLink = true;
      final url = ref.read(initialConfigProvider).livingWillUrl;
      final ok = await ref.read(linkOpenerProvider)(Uri.parse(url));
      if (!ok && mounted) {
        _awayAtLink = false;
        showMessage(
          ScaffoldMessenger.of(context),
          context.l10n.openLinkFailed(url),
        );
      }
      return;
    }
    final route = chatActionRoutes[action];
    if (route != null && mounted) context.go(route);
  }

  Future<void> _keep() async {
    final router = GoRouter.of(context);
    if (!widget.signedIn) {
      ref.read(draftProvider.notifier).markPlanReady();
      router.go('/signup');
      return;
    }
    final saved = await runMutation(
      context,
      ref,
      (r) => r.plan.savePlan(ref.read(draftProvider).answers),
      success: context.l10n.renewSaved,
    );
    if (saved == null) return;
    ref.read(draftProvider.notifier).clear();
    router.go('/plan');
  }

  Future<void> _startOver() async {
    final tr = context.l10n;
    final ok = await confirmDialog(
      context,
      title: tr.chatStartOver,
      body: tr.chatStartOverBody,
      confirm: tr.chatStartOver,
    );
    if (!ok) return;
    ref.read(draftProvider.notifier).setChat(const ChatState());
    await _send(const ChatInput.event('start'));
  }

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final chat = ref.watch(draftProvider.select((d) => d.chat));
    final open = chat.openQuestion;

    return Scaffold(
      appBar: AppBar(
        leading: widget.signedIn
            ? BackButton(onPressed: () => context.go('/home'))
            : null,
        title: Text(tr.chatTitle),
        actions: [
          IconButton(
            key: const Key('chat-speak'),
            tooltip: _speak ? tr.chatSpeakOff : tr.chatSpeakOn,
            isSelected: _speak,
            onPressed: _toggleSpeak,
            icon: Icon(_speak ? Icons.volume_up : Icons.volume_off_outlined),
          ),
          IconButton(
            key: const Key('chat-start-over'),
            tooltip: tr.chatStartOver,
            onPressed: _busy || chat.isEmpty ? null : _startOver,
            icon: const Icon(Icons.restart_alt),
          ),
          if (!widget.signedIn) const LanguageSwitch(),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                key: const Key('chat-list'),
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                children: [
                  for (final m in chat.messages)
                    _Bubble(
                      message: m,
                      signedIn: widget.signedIn,
                      onCard: _openCard,
                    ),
                  if (_busy)
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: BreathingDot(),
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    tr.chatNote,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (chat.done) _keepBar(tr),
            if (open != null && !_busy) _choices(open),
            _composer(tr),
          ],
        ),
      ),
    );
  }

  Widget _keepBar(AppLocalizations tr) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilledButton.icon(
          key: const Key('chat-keep'),
          onPressed: _busy ? null : _keep,
          icon: const Icon(Icons.bookmark_add_outlined),
          label: Text(widget.signedIn ? tr.renewSave : tr.keepPlan),
        ),
        if (!widget.signedIn)
          TextButton(
            onPressed: () {
              ref.read(draftProvider.notifier).markPlanReady();
              context.go('/signin');
            },
            child: Text(tr.haveAccountSignIn),
          ),
      ],
    ),
  );

  /// The open question's answers as chips. Single answers send on tap;
  /// several answers send with the chip row's Send.
  Widget _choices(PrepQuestion q) {
    final multi = q.type == PrepAnswerType.multi;
    void toggle(PrepOption o) {
      if (!multi) {
        _send(
          ChatInput.answer(PrepAnswer(questionId: q.id, optionIds: [o.id])),
        );
        return;
      }
      setState(() {
        if (_picks.contains(o.id)) {
          _picks.remove(o.id);
        } else if (o.exclusive) {
          _picks
            ..clear()
            ..add(o.id);
        } else {
          _picks
            ..removeWhere(
              (id) => q.options.any((x) => x.id == id && x.exclusive),
            )
            ..add(o.id);
        }
      });
    }

    // A reply that answered a worry carries its follow-up silently; say
    // what the chips are for.
    final chat = ref.read(draftProvider).chat;
    final quiet = chat.messages.isNotEmpty && chat.messages.last.quietQuestion;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (quiet)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: Text(
                q.text,
                key: const Key('chips-question'),
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(color: AppColors.inkMuted),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: ListView.separated(
                    key: const Key('chat-chips'),
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: q.options.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final o = q.options[i];
                      return FilterChip(
                        key: Key('chip-${o.id}'),
                        label: Text(o.label),
                        selected: _picks.contains(o.id),
                        showCheckmark: multi,
                        onSelected: (_) => toggle(o),
                      );
                    },
                  ),
                ),
              ),
              if (multi)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: FilledButton(
                    key: const Key('chip-send'),
                    onPressed: _picks.isEmpty
                        ? null
                        : () => _send(
                            ChatInput.answer(
                              PrepAnswer(
                                questionId: q.id,
                                optionIds: q.options
                                    .map((o) => o.id)
                                    .where(_picks.contains)
                                    .toList(),
                              ),
                            ),
                          ),
                    child: Text(context.l10n.chatSend),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _composer(AppLocalizations tr) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
    child: Row(
      children: [
        IconButton(
          key: const Key('chat-mic'),
          tooltip: _listening ? tr.chatMicStop : tr.chatMic,
          onPressed: _busy ? null : _toggleMic,
          style: IconButton.styleFrom(
            backgroundColor: _listening ? AppColors.peach : AppColors.surface,
            side: const BorderSide(color: AppColors.border),
          ),
          icon: Icon(
            _listening ? Icons.stop_rounded : Icons.mic_none,
            color: _listening ? AppColors.demo : AppColors.accent,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            key: const Key('chat-input'),
            controller: _text,
            minLines: 1,
            maxLines: 4,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _sendText(),
            decoration: InputDecoration(
              hintText: _listening ? tr.chatListening : tr.chatTypeHint,
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          key: const Key('chat-send'),
          tooltip: tr.chatSend,
          onPressed: _busy ? null : _sendText,
          icon: const Icon(Icons.send_rounded),
        ),
      ],
    ),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.message,
    required this.signedIn,
    required this.onCard,
  });

  final ChatMessage message;
  final bool signedIn;
  final ValueChanged<String> onCard;

  @override
  Widget build(BuildContext context) {
    final mine = message.from == ChatSender.patient;
    final t = Theme.of(context).textTheme;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.8;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth.clamp(0, 560)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: mine ? AppColors.accent : AppColors.surface,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(mine ? 18 : 6),
                  bottomRight: Radius.circular(mine ? 6 : 18),
                ),
                border: mine ? null : Border.all(color: AppColors.border),
              ),
              child: Text(
                message.text,
                style: t.bodyLarge?.copyWith(
                  color: mine ? Colors.white : AppColors.ink,
                ),
              ),
            ),
          ),
          for (final c in message.cards)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth.clamp(0, 560)),
                child: _Card(card: c, signedIn: signedIn, onCard: onCard),
              ),
            ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.card,
    required this.signedIn,
    required this.onCard,
  });

  final ChatCard card;
  final bool signedIn;
  final ValueChanged<String> onCard;

  @override
  Widget build(BuildContext context) {
    final tr = context.l10n;
    final t = Theme.of(context).textTheme;
    final action = card.action;
    final outside = action == 'open_e_living_will';
    final canOpen =
        action != null &&
        (outside || (signedIn && chatActionRoutes.containsKey(action)));

    return Container(
      key: Key('card-${action ?? card.kind.name}'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card.kind == ChatCardKind.action
            ? AppColors.surface
            : AppColors.accentSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: card.kind == ChatCardKind.action
              ? AppColors.accent
              : Colors.transparent,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(card.title, style: t.titleSmall),
          if (card.body != null) ...[
            const SizedBox(height: 4),
            Text(card.body!, style: t.bodySmall),
          ],
          if (card.kind == ChatCardKind.plan)
            for (final i in card.items) PlanItemTile(item: i),
          if (canOpen) ...[
            const SizedBox(height: 10),
            FilledButton.tonalIcon(
              key: Key('open-card-$action'),
              onPressed: () => onCard(action),
              icon: Icon(outside ? Icons.open_in_new : Icons.arrow_forward),
              label: Text(outside ? tr.lwOpen : tr.open),
            ),
          ] else if (action != null && !outside) ...[
            const SizedBox(height: 8),
            Text(tr.chatAfterSignUp, style: t.labelMedium),
          ],
        ],
      ),
    );
  }
}
