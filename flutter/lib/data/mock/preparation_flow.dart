import '../../l10n/l10n.dart';
import '../models/preparation.dart';

/// Local stand-in for the backend's adaptive "prepare for when I am gone"
/// question set. FastAPI owns the real one (RAG over approved content); this
/// mirrors its contract: answers in, next question or finished plan out.
/// Text lives in the ARB files (`q*`, `opt*`, `item*` keys).
class _Node {
  const _Node(
    this.id,
    this.type,
    this.options, {
    this.exclusive = const {},
    this.optional = false,
  });

  final String id;
  final PrepAnswerType type;
  final List<String> options;
  final Set<String> exclusive;
  final bool optional;
}

const _readiness = _Node('readiness', PrepAnswerType.single, [
  'not_started',
  'thought',
  'started',
  'mostly',
]);

const _topics = _Node(
  'topics',
  PrepAnswerType.multi,
  [
    'living_will',
    'loved_one',
    'assets',
    'funeral',
    'lawyer',
    'house',
    'message',
    'digital',
    'unsure',
  ],
  exclusive: {'unsure'},
);

/// One follow-up per topic, asked in priority order: Living Will and funeral
/// first.
const _followUps = <String, _Node>{
  'living_will': _Node('lw_status', PrepAnswerType.single, [
    'never_heard',
    'not_made',
    'made',
  ]),
  'funeral': _Node('religion', PrepAnswerType.single, [
    'buddhist',
    'christian',
    'muslim',
    'other',
    'none',
  ]),
  'loved_one': _Node('loved_one', PrepAnswerType.single, [
    'spouse',
    'child',
    'parent',
    'sibling',
    'friend',
    'other',
  ]),
  'assets': _Node('assets_kind', PrepAnswerType.multi, [
    'property',
    'bank',
    'vehicle',
    'investment',
  ]),
  'lawyer': _Node('will_status', PrepAnswerType.single, [
    'has_will',
    'need_lawyer',
    'unsure',
  ]),
  'house': _Node('house_help', PrepAnswerType.multi, [
    'cleaning',
    'move_items',
    'donate_items',
  ]),
  'digital': _Node('digital_kind', PrepAnswerType.multi, [
    'social',
    'email',
    'banking',
    'subscriptions',
  ]),
  'message': _Node('message_to', PrepAnswerType.text, [], optional: true),
};

/// "Not sure" still gets the two things that matter most.
Set<String> _chosenTopics(PrepAnswer topics) => topics.has('unsure')
    ? {'living_will', 'funeral'}
    : topics.optionIds.toSet();

/// The question path for the answers so far. Follow-ups depend on the topics
/// answer, so the path grows once it is known.
List<_Node> _path(Map<String, PrepAnswer> byId) {
  final topics = byId['topics'];
  if (topics == null || !_valid(_topics, topics)) return [_readiness, _topics];
  final chosen = _chosenTopics(topics);
  return [
    _readiness,
    _topics,
    for (final e in _followUps.entries)
      if (chosen.contains(e.key)) e.value,
  ];
}

/// Replays [answers] along the question path. Answers off the path (left
/// over from topics the user unticked) are dropped.
PrepStep preparationStep(List<PrepAnswer> answers, String lang) {
  final l = l10nFor(lang);
  final byId = {for (final a in answers) a.questionId: a};
  final path = _path(byId);
  final kept = <PrepAnswer>[];
  for (final node in path) {
    final a = byId[node.id];
    if (a == null || !_valid(node, a)) {
      return PrepStep(
        answers: kept,
        question: _question(l, node),
        // Before topics are known, assume three follow-ups.
        progress: kept.length / (kept.length < 2 ? 5 : path.length),
      );
    }
    kept.add(a);
  }
  return PrepStep(
    answers: kept,
    progress: 1,
    plan: _plan(l, kept),
    summary: _summary(l, byId['readiness']!),
  );
}

bool _valid(_Node n, PrepAnswer a) => switch (n.type) {
  PrepAnswerType.text => n.optional || (a.text?.trim().isNotEmpty ?? false),
  PrepAnswerType.single =>
    a.optionIds.length == 1 && n.options.contains(a.optionIds.single),
  PrepAnswerType.multi =>
    a.optionIds.isNotEmpty && a.optionIds.every(n.options.contains),
};

PrepQuestion _question(AppLocalizations l, _Node n) => PrepQuestion(
  id: n.id,
  type: n.type,
  text: _questionText(l, n.id),
  help: _questionHelp(l, n.id),
  optional: n.optional,
  options: [
    for (final o in n.options)
      PrepOption(
        id: o,
        label: _optionLabel(l, n.id, o),
        exclusive: n.exclusive.contains(o),
      ),
  ],
);

String _questionText(AppLocalizations l, String id) => switch (id) {
  'readiness' => l.qReadiness,
  'topics' => l.qTopics,
  'lw_status' => l.qLivingWill,
  'religion' => l.qReligion,
  'loved_one' => l.qLovedOne,
  'assets_kind' => l.qAssets,
  'will_status' => l.qWill,
  'house_help' => l.qHouse,
  'digital_kind' => l.qDigital,
  _ => l.qMessage,
};

String? _questionHelp(AppLocalizations l, String id) => switch (id) {
  'readiness' => l.qReadinessHelp,
  'topics' => l.qTopicsHelp,
  'lw_status' => l.qLivingWillHelp,
  'assets_kind' || 'house_help' || 'digital_kind' => l.qPickAny,
  'message_to' => l.qMessageHelp,
  _ => null,
};

String _optionLabel(AppLocalizations l, String q, String o) => switch (o) {
  'not_started' => l.optNotStarted,
  'thought' => l.optThought,
  'started' => l.optStarted,
  'mostly' => l.optMostly,
  'living_will' => l.optTopicLivingWill,
  'loved_one' => l.optTopicLovedOne,
  'assets' => l.optTopicAssets,
  'funeral' => l.optTopicFuneral,
  'lawyer' => l.optTopicLawyer,
  'house' => l.optTopicHouse,
  'message' => l.optTopicMessage,
  'digital' => l.optTopicDigital,
  'unsure' when q == 'topics' => l.optTopicUnsure,
  'unsure' => l.optUnsure,
  'never_heard' => l.optNeverHeard,
  'not_made' => l.optNotMade,
  'made' => l.optMade,
  'buddhist' => l.optBuddhist,
  'christian' => l.optChristian,
  'muslim' => l.optMuslim,
  'other' => l.optOther,
  'none' => l.optNoReligion,
  'spouse' => l.optSpouse,
  'child' => l.optChild,
  'parent' => l.optParent,
  'sibling' => l.optSibling,
  'friend' => l.optFriend,
  'property' => l.optProperty,
  'bank' => l.optBank,
  'vehicle' => l.optVehicle,
  'investment' => l.optInvestment,
  'has_will' => l.optHasWill,
  'need_lawyer' => l.optNeedLawyer,
  'cleaning' => l.optCleaning,
  'move_items' => l.optMoveItems,
  'donate_items' => l.optDonateItems,
  'social' => l.optSocial,
  'email' => l.optEmail,
  'banking' => l.optBanking,
  'subscriptions' => l.optSubscriptions,
  _ => o,
};

String _summary(AppLocalizations l, PrepAnswer readiness) =>
    switch (readiness.optionIds.single) {
      'not_started' => l.summaryNotStarted,
      'thought' => l.summaryThought,
      'started' => l.summaryStarted,
      _ => l.summaryMostly,
    };

List<PrepItem> _plan(AppLocalizations l, List<PrepAnswer> answers) {
  final a = {for (final x in answers) x.questionId: x};
  bool has(String q, String o) => a[q]?.has(o) ?? false;
  final topics = _chosenTopics(a['topics']!);
  PrepItem item(String id, String title, String detail, [String? action]) =>
      PrepItem(id: id, title: title, detail: detail, action: action);

  return [
    has('lw_status', 'made')
        ? item(
            'living_will',
            l.itemShareLivingWill,
            l.itemShareLivingWillDetail,
            'living_will',
          )
        : item(
            'living_will',
            l.itemLivingWill,
            l.itemLivingWillDetail,
            'living_will',
          ),
    item(
      'funeral',
      l.itemFuneral,
      has('religion', 'muslim')
          ? l.itemFuneralMuslimDetail
          : has('religion', 'christian')
          ? l.itemFuneralChristianDetail
          : l.itemFuneralDetail,
      'funeral',
    ),
    if (topics.contains('loved_one'))
      item('family', l.itemFamily, l.itemFamilyDetail, 'family'),
    if (topics.contains('loved_one'))
      item('therapy', l.itemTherapy, l.itemTherapyDetail, 'therapy'),
    if (topics.contains('assets'))
      item('assets', l.itemAssets, l.itemAssetsDetail, 'documents'),
    if (topics.contains('lawyer'))
      has('will_status', 'has_will')
          ? item('will', l.itemKeepWill, l.itemKeepWillDetail, 'documents')
          : item('will', l.itemLawyer, l.itemLawyerDetail, 'service:lawyer'),
    if (topics.contains('house'))
      item('house', l.itemHouse, l.itemHouseDetail, 'service:cleaning'),
    if (topics.contains('digital'))
      item('digital', l.itemDigital, l.itemDigitalDetail, 'documents'),
    if (topics.contains('message'))
      item('message', l.itemMessage, l.itemMessageDetail, 'message'),
    item('id_documents', l.itemIdDocs, l.itemIdDocsDetail, 'documents'),
  ];
}

// ------------------------------------------------- shared with the chat engine

/// Topics in the order the follow-ups are asked: Living Will and funeral
/// first.
List<String> get topicPriority => _followUps.keys.toList();

/// The follow-up question id for [topic] (`living_will` → `lw_status`).
String followUpFor(String topic) => _followUps[topic]!.id;

/// Any question of the flow by id, in [lang].
PrepQuestion prepQuestion(String id, String lang) {
  final node = id == _readiness.id
      ? _readiness
      : id == _topics.id
      ? _topics
      : _followUps.values.firstWhere((n) => n.id == id);
  return _question(l10nFor(lang), node);
}

/// Whether [a] is a complete answer to its question.
bool prepAnswerValid(PrepAnswer a) {
  final node = a.questionId == _readiness.id
      ? _readiness
      : a.questionId == _topics.id
      ? _topics
      : _followUps.values.where((n) => n.id == a.questionId).firstOrNull;
  return node != null && _valid(node, a);
}

/// The topics a `topics` answer stands for ("not sure" → Living Will and
/// funeral).
Set<String> chosenTopics(PrepAnswer topics) => _chosenTopics(topics);
