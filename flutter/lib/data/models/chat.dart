import 'json.dart';
import 'preparation.dart';

enum ChatSender {
  patient,
  mitr;

  static ChatSender fromName(String? n) =>
      values.firstWhere((v) => v.name == n, orElse: () => mitr);
}

/// What a card under a Mitr message lets the patient do.
enum ChatCardKind {
  /// Plain explanation (e.g. what a Living Will is).
  info,

  /// Opens a screen or an outside link: see [ChatCard.action].
  action,

  /// The plan so far.
  plan;

  static ChatCardKind fromName(String? n) =>
      values.firstWhere((v) => v.name == n, orElse: () => info);
}

class ChatCard {
  const ChatCard({
    required this.kind,
    required this.title,
    this.body,
    this.action,
    this.items = const [],
  });

  final ChatCardKind kind;
  final String title;
  final String? body;

  /// `open_e_living_will`, `living_will`, `therapist`, `funeral`,
  /// `documents`, `family`. Unknown actions show no button.
  final String? action;

  /// Plan items, for [ChatCardKind.plan].
  final List<PrepItem> items;

  factory ChatCard.fromJson(Map<String, dynamic> j) => ChatCard(
    kind: ChatCardKind.fromName(j['kind'] as String?),
    title: j['title'] as String? ?? '',
    body: j['body'] as String?,
    action: j['action'] as String?,
    items: [
      for (final i in (j['items'] as List? ?? const []))
        PrepItem.fromJson(i as Map<String, dynamic>),
    ],
  );

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'title': title,
    'body': body,
    'action': action,
    'items': items.map((i) => i.toJson()).toList(),
  };
}

class ChatMessage {
  const ChatMessage({
    required this.from,
    required this.text,
    required this.at,
    this.question,
    this.cards = const [],
    this.quietQuestion = false,
  });

  final ChatSender from;

  /// [question] rides along without being asked in [text] (Mitr answered a
  /// worry; the follow-up is optional). The app labels the chips.
  final bool quietQuestion;
  final String text;
  final DateTime at;

  /// A Mitr message may ask something with answer chips. The patient can
  /// tap one or answer in their own words.
  final PrepQuestion? question;
  final List<ChatCard> cards;

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
    from: ChatSender.fromName(j['from'] as String?),
    text: j['text'] as String? ?? '',
    at: parseDate(j['at']) ?? DateTime.now(),
    question: j['question'] is Map<String, dynamic>
        ? PrepQuestion.fromJson(j['question'] as Map<String, dynamic>)
        : null,
    cards: [
      for (final c in (j['cards'] as List? ?? const []))
        ChatCard.fromJson(c as Map<String, dynamic>),
    ],
    quietQuestion: j['quietQuestion'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'from': from.name,
    'quietQuestion': quietQuestion,
    'text': text,
    'at': dateToJson(at),
    if (question != null) 'question': question!.toJson(),
    'cards': cards.map((c) => c.toJson()).toList(),
  };
}

/// What the patient sent this turn: words, a tapped answer, or an app event
/// (`start` to open the conversation, `returned` after visiting the
/// e-Living Will site).
class ChatInput {
  const ChatInput.text(String this.text) : answer = null, event = null;
  const ChatInput.answer(PrepAnswer this.answer, {this.text}) : event = null;
  const ChatInput.event(String this.event) : text = null, answer = null;

  final String? text;
  final PrepAnswer? answer;
  final String? event;

  Map<String, dynamic> toJson() => {
    'text': ?text,
    if (answer != null) 'answer': answer!.toJson(),
    'event': ?event,
  };
}

/// The whole conversation. The backend is stateless: the app sends it all
/// back with each input, like the old question flow.
class ChatState {
  const ChatState({
    this.messages = const [],
    this.slots = const [],
    this.done = false,
  });

  final List<ChatMessage> messages;

  /// Structured answers gathered so far, in the same shape the plan builder
  /// takes (`readiness`, `topics`, `lw_status`, ...).
  final List<PrepAnswer> slots;

  /// The plan has been shown; signing up or saving keeps it.
  final bool done;

  bool get isEmpty => messages.isEmpty;

  /// The question Mitr is waiting on, if any.
  PrepQuestion? get openQuestion {
    for (final m in messages.reversed) {
      if (m.from == ChatSender.patient) return null;
      if (m.question != null) return m.question;
    }
    return null;
  }

  factory ChatState.fromJson(Map<String, dynamic> j) => ChatState(
    messages: [
      for (final m in (j['messages'] as List? ?? const []))
        ChatMessage.fromJson(m as Map<String, dynamic>),
    ],
    slots: [
      for (final a in (j['slots'] as List? ?? const []))
        PrepAnswer.fromJson(a as Map<String, dynamic>),
    ],
    done: j['done'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'messages': messages.map((m) => m.toJson()).toList(),
    'slots': slots.map((a) => a.toJson()).toList(),
    'done': done,
  };
}
