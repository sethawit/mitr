import '../../l10n/l10n.dart';
import '../models/chat.dart';
import '../models/preparation.dart';
import 'preparation_flow.dart';

/// Local stand-in for the backend's conversation (FastAPI + InterSystems
/// IRIS: RAG over approved guidance and the patient's own words). Mirrors its
/// contract: the whole conversation in, the next Mitr messages out.
///
/// It listens for worries in Thai or English, turns them into the same
/// structured slots the plan builder takes, asks one follow-up at a time and
/// offers cards (Living Will, therapist, funeral, documents).

/// Keywords per topic, lower-case, Thai and English.
const _intents = <String, List<String>>{
  'living_will': [
    'living will',
    'ลิฟวิ่ง',
    'เจ็บ',
    'ปวด',
    'ทรมาน',
    'ทรุด',
    'ท่อช่วยหายใจ',
    'ใส่ท่อ',
    'ยื้อ',
    'ปั๊มหัวใจ',
    'ไอซียู',
    'icu',
    'pain',
    'hurt',
    'suffer',
    'tube',
    'ventilator',
    'resuscitat',
    'cpr',
    'treatment',
  ],
  'loved_one': [
    'ลูก',
    'แม่',
    'พ่อ',
    'ครอบครัว',
    'สามี',
    'ภรรยา',
    'หลาน',
    'คนข้างหลัง',
    'child',
    'kid',
    'son',
    'daughter',
    'mother',
    'mom',
    'father',
    'dad',
    'family',
    'husband',
    'wife',
    'grand',
  ],
  'funeral': [
    'งานศพ',
    'ศพ',
    'วัด',
    'โบสถ์',
    'มัสยิด',
    'เผา',
    'ฝัง',
    'โลง',
    'funeral',
    'temple',
    'church',
    'mosque',
    'cremat',
    'burial',
    'bury',
    'coffin',
  ],
  'assets': [
    'ทรัพย์สิน',
    'ที่ดิน',
    'โฉนด',
    'บัญชีธนาคาร',
    'เงินเก็บ',
    'asset',
    'land',
    'property',
    'bank',
    'savings',
    'money',
  ],
  'lawyer': [
    'พินัยกรรม',
    'ทนาย',
    'กฎหมาย',
    'มรดก',
    'lawyer',
    'legal',
    'my will',
    'a will',
    'inheritance',
  ],
  'house': [
    'ทำความสะอาด',
    'ขนของ',
    'ข้าวของ',
    'บริจาค',
    'clean',
    'belongings',
    'donate',
    'moving',
  ],
  'digital': [
    'เฟซบุ๊ก',
    'เฟสบุ๊ค',
    'facebook',
    'ไลน์',
    'โซเชียล',
    'อีเมล',
    'social',
    'email',
    'instagram',
    'online account',
  ],
  'message': [
    'ข้อความ',
    'บอกลา',
    'จดหมาย',
    'ฝากบอก',
    'message',
    'letter',
    'goodbye',
    'say to',
  ],
};

/// Who the patient worries about, when they say it outright.
const _relations = <String, List<String>>{
  'child': ['ลูก', 'child', 'kid', 'son', 'daughter'],
  'parent': ['แม่', 'พ่อ', 'mother', 'mom', 'father', 'dad', 'parent'],
  'spouse': ['สามี', 'ภรรยา', 'แฟน', 'husband', 'wife', 'partner'],
  'sibling': [
    'พี่สาว',
    'พี่ชาย',
    'น้องสาว',
    'น้องชาย',
    'brother',
    'sister',
    'sibling',
  ],
};

const _showPlan = [
  'ดูแผน',
  'แผนของฉัน',
  'show my plan',
  'see my plan',
  'my plan',
];

Set<String> detectTopics(String text) {
  final t = text.toLowerCase();
  return {
    for (final e in _intents.entries)
      if (e.value.any(t.contains)) e.key,
  };
}

bool _any(String text, List<String> words) {
  final t = text.toLowerCase();
  return words.any(t.contains);
}

/// Chat-only answers kept beside the plan slots.
const _lwLink = 'lw_link';
const _lwDone = 'lw_done';
String _cardSent(String topic) => 'card_$topic';

PrepAnswer _mark(String id) => PrepAnswer(questionId: id, optionIds: ['sent']);

ChatState chatReply(
  ChatState state,
  ChatInput input,
  String lang, {
  DateTime? now,
}) {
  final l = l10nFor(lang);
  final at = now ?? DateTime.now();
  final slots = {for (final a in state.slots) a.questionId: a};
  final out = <ChatMessage>[];
  var done = state.done;

  void say(
    String text, {
    PrepQuestion? question,
    List<ChatCard> cards = const [],
    bool quiet = false,
  }) => out.add(
    ChatMessage(
      from: ChatSender.mitr,
      text: text,
      at: at,
      question: question,
      cards: cards,
      quietQuestion: quiet,
    ),
  );

  void addTopics(Set<String> topics) {
    final had = slots['topics']?.optionIds ?? const <String>[];
    var merged = {...had, ...topics};
    if (merged.length > 1) merged = merged..remove('unsure');
    slots['topics'] = PrepAnswer(
      questionId: 'topics',
      optionIds: merged.toList(),
    );
  }

  ChatState result() => ChatState(
    messages: [...state.messages, ...out],
    slots: slots.values.toList(),
    done: done,
  );

  // -------------------------------------------------------------- the input

  if (input.event == 'start') {
    if (state.messages.isNotEmpty) return state;
    say(l.chatGreeting);
    say(l.chatAskWorry, question: prepQuestion('topics', lang));
    return result();
  }

  if (input.event == 'returned') {
    final waiting = slots.containsKey(_lwLink) && !slots.containsKey(_lwDone);
    if (!waiting) return state;
    say(l.chatAskLwDone, question: _lwDoneQuestion(l));
    return result();
  }

  final open = state.openQuestion;
  PrepAnswer? answer = input.answer;
  final text = input.text?.trim() ?? '';

  out.add(
    ChatMessage(
      from: ChatSender.patient,
      text: text.isNotEmpty ? text : _labels(open, answer),
      at: at,
    ),
  );

  // Words that pick one of the offered answers count as tapping it.
  if (answer == null && open != null && text.isNotEmpty) {
    answer = _matchOption(open, text);
  }
  final newTopics = text.isEmpty ? <String>{} : detectTopics(text);
  final hadTopics = {...?slots['topics']?.optionIds};

  if (answer != null) {
    switch (answer.questionId) {
      case 'topics':
        addTopics(answer.optionIds.toSet());
      case _lwDone:
        slots[_lwDone] = answer;
        if (answer.has('yes')) {
          slots['lw_status'] = const PrepAnswer(
            questionId: 'lw_status',
            optionIds: ['made'],
          );
          say(l.chatLwDoneYes);
        } else {
          say(l.chatLwDoneNotYet);
        }
      default:
        slots[answer.questionId] = answer;
    }
  }
  if (newTopics.isNotEmpty) addTopics(newTopics);
  // "I worry about my mother" already says who.
  if (newTopics.contains('loved_one') && !slots.containsKey('loved_one')) {
    final t = text.toLowerCase();
    for (final e in _relations.entries) {
      if (e.value.any(t.contains)) {
        slots['loved_one'] = PrepAnswer(
          questionId: 'loved_one',
          optionIds: [e.key],
        );
        break;
      }
    }
  }

  final asksPlan = _any(text, _showPlan);
  if (answer == null && newTopics.isEmpty && !asksPlan) {
    if (done) {
      say(l.chatAnythingElse, question: prepQuestion('topics', lang));
    } else {
      say(l.chatNotSure, question: prepQuestion('topics', lang));
    }
    return result();
  }

  // A worry said in their own words is answered right away with what Mitr
  // can do about it; its follow-up question rides along as optional chips.
  final raised = newTopics.difference(hadTopics);
  if (answer == null && raised.isNotEmpty) {
    final ordered = topicPriority.where(raised.contains).toList();
    for (final topic in ordered) {
      final (line, cards) = _answerFor(l, topic, slots, text);
      slots[_cardSent(topic)] = _mark(_cardSent(topic));
      if (topic == 'living_will') slots[_lwLink] = _mark(_lwLink);
      final qid = followUpFor(topic);
      final pending = slots[qid] == null || !prepAnswerValid(slots[qid]!);
      final ask = topic == ordered.last && pending;
      say(
        line,
        cards: cards,
        question: ask ? prepQuestion(qid, lang) : null,
        quiet: ask,
      );
    }
    return result();
  }

  // ---------------------------------------------------- what to ask next

  final topicsAnswer = slots['topics'];
  if (topicsAnswer == null || !prepAnswerValid(topicsAnswer)) {
    say(l.chatAskWorry, question: prepQuestion('topics', lang));
    return result();
  }
  final chosen = chosenTopics(topicsAnswer);

  for (final topic in topicPriority) {
    if (!chosen.contains(topic)) continue;
    final qid = followUpFor(topic);
    final a = slots[qid];
    if (a == null || !prepAnswerValid(a)) {
      say(_lead(l, topic), question: prepQuestion(qid, lang));
      return result();
    }
    if (slots.containsKey(_cardSent(topic))) continue;
    final card = _cardFor(l, topic, a, lang);
    slots[_cardSent(topic)] = _mark(_cardSent(topic));
    if (topic == 'living_will' && !a.has('made')) {
      slots[_lwLink] = _mark(_lwLink);
      say(
        l.chatLwExplain,
        cards: [
          ChatCard(
            kind: ChatCardKind.info,
            title: l.lwWhatTitle,
            body: l.lwWhatBody,
          ),
          ChatCard(
            kind: ChatCardKind.action,
            title: l.lwOpen,
            body: l.lwMakeBody,
            action: 'open_e_living_will',
          ),
        ],
      );
    } else if (card != null) {
      say(card.$1, cards: [card.$2]);
    }
  }

  final readiness = slots['readiness'];
  if (readiness == null || !prepAnswerValid(readiness)) {
    say(l.chatAskReadiness, question: prepQuestion('readiness', lang));
    return result();
  }

  final step = preparationStep(slots.values.toList(), lang);
  if (step.isDone) {
    done = true;
    say(
      l.chatPlanReady,
      cards: [
        ChatCard(
          kind: ChatCardKind.plan,
          title: l.planTitle,
          body: step.summary,
          items: step.plan,
        ),
      ],
    );
  }
  return result();
}

PrepQuestion _lwDoneQuestion(AppLocalizations l) => PrepQuestion(
  id: _lwDone,
  type: PrepAnswerType.single,
  text: l.chatAskLwDone,
  options: [
    PrepOption(id: 'yes', label: l.optDoneYes),
    PrepOption(id: 'not_yet', label: l.optDoneNotYet),
  ],
);

String _labels(PrepQuestion? q, PrepAnswer? a) {
  if (a == null) return '';
  final labels = {
    for (final o in q?.options ?? const <PrepOption>[]) o.id: o.label,
  };
  return a.optionIds.map((id) => labels[id] ?? id).join(', ');
}

PrepAnswer? _matchOption(PrepQuestion q, String text) {
  final t = text.toLowerCase();
  final hits = [
    for (final o in q.options)
      if (o.label.length > 1 && t.contains(o.label.toLowerCase())) o.id,
  ];
  if (hits.isEmpty) return null;
  return PrepAnswer(
    questionId: q.id,
    optionIds: q.type == PrepAnswerType.single ? [hits.first] : hits,
  );
}

String _lead(AppLocalizations l, String topic) => switch (topic) {
  'living_will' => l.chatLeadLivingWill,
  'loved_one' => l.chatLeadLovedOne,
  'funeral' => l.chatLeadFuneral,
  'assets' => l.chatLeadAssets,
  'lawyer' => l.chatLeadLawyer,
  'house' => l.chatLeadHouse,
  'digital' => l.chatLeadDigital,
  _ => l.chatLeadMessage,
};

/// What Mitr says and shows once a topic's follow-up is answered.
(String, ChatCard)? _cardFor(
  AppLocalizations l,
  String topic,
  PrepAnswer a,
  String lang,
) {
  switch (topic) {
    case 'loved_one':
      final who = prepQuestion(
        'loved_one',
        lang,
      ).options.firstWhere((o) => a.has(o.id)).label.toLowerCase();
      return (
        l.chatTherapistLead,
        ChatCard(
          kind: ChatCardKind.action,
          title: l.chatTherapistCard(who),
          body: l.chatTherapistBody,
          action: 'therapist',
        ),
      );
    case 'funeral':
      return (
        l.chatFuneralLead,
        ChatCard(
          kind: ChatCardKind.action,
          title: l.chatFuneralCard,
          body: l.chatFuneralBody,
          action: 'funeral',
        ),
      );
    case 'assets':
      return (
        l.chatDocsLead,
        ChatCard(
          kind: ChatCardKind.action,
          title: l.chatDocsCard,
          body: l.chatDocsBody,
          action: 'documents',
        ),
      );
    default:
      return null;
  }
}

/// Mitr's direct answer to a worry raised in the patient's own words.
(String, List<ChatCard>) _answerFor(
  AppLocalizations l,
  String topic,
  Map<String, PrepAnswer> slots,
  String text,
) {
  final t = text.toLowerCase();
  switch (topic) {
    case 'living_will':
      return (
        l.chatAnswerLivingWill,
        [
          ChatCard(
            kind: ChatCardKind.info,
            title: l.lwWhatTitle,
            body: l.lwWhatBody,
          ),
          ChatCard(
            kind: ChatCardKind.action,
            title: l.lwOpen,
            body: l.lwMakeBody,
            action: 'open_e_living_will',
          ),
        ],
      );
    case 'loved_one':
      final child = slots['loved_one']?.has('child') ?? false;
      final line = !child
          ? l.chatAnswerTherapyAdult
          : ['daughter', 'ลูกสาว'].any(t.contains)
          ? l.chatAnswerTherapyShe
          : ['son', 'ลูกชาย'].any(t.contains)
          ? l.chatAnswerTherapyHe
          : l.chatAnswerTherapyChild;
      return (
        line,
        [
          ChatCard(
            kind: ChatCardKind.action,
            title: child ? l.chatTherapistCardChild : l.chatTherapistCardAdult,
            body: l.chatTherapistBody,
            action: 'therapist',
          ),
        ],
      );
    case 'funeral':
      return (
        l.chatAnswerFuneral,
        [
          ChatCard(
            kind: ChatCardKind.action,
            title: l.chatFuneralCard,
            body: l.chatFuneralBody,
            action: 'funeral',
          ),
        ],
      );
    case 'assets':
      return (
        l.chatDocsLead,
        [
          ChatCard(
            kind: ChatCardKind.action,
            title: l.chatDocsCard,
            body: l.chatDocsBody,
            action: 'documents',
          ),
        ],
      );
    default:
      return (_lead(l, topic), const []);
  }
}
