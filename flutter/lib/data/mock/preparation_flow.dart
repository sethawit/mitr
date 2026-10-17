import '../../l10n/l10n.dart';
import '../models/preparation.dart';

/// Local stand-in for the backend's adaptive "prepare for when I am gone"
/// question set. FastAPI owns the real one; this mirrors its contract:
/// answers in, next question or finished plan out. Text lives in the ARB
/// files (`prep*` keys).
class _Node {
  const _Node(
    this.id,
    this.type,
    this.options, {
    this.exclusive = const {},
    this.optional = false,
    this.next,
  });

  final String id;
  final PrepAnswerType type;
  final List<String> options;
  final Set<String> exclusive;
  final bool optional;

  /// Next question id given this node's answer; null ends the flow.
  final String? Function(PrepAnswer answer)? next;
}

const _first = 'trusted_person';

final _nodes = {
  for (final n in [
    _Node('trusted_person', PrepAnswerType.single, [
      'spouse',
      'child',
      'sibling',
      'friend',
      'unsure',
    ], next: (_) => 'assets'),
    _Node('assets', PrepAnswerType.single, [
      'yes',
      'no',
      'unsure',
    ], next: (a) => a.has('yes') ? 'will' : 'insurance'),
    _Node('will', PrepAnswerType.single, [
      'has_will',
      'in_progress',
      'no_will',
    ], next: (_) => 'insurance'),
    _Node(
      'insurance',
      PrepAnswerType.multi,
      ['life', 'social_security', 'gov_pension', 'none'],
      exclusive: {'none'},
      next: (_) => 'care_wishes',
    ),
    _Node('care_wishes', PrepAnswerType.single, [
      'recorded',
      'want_to',
      'not_now',
    ], next: (_) => 'dependents'),
    _Node(
      'dependents',
      PrepAnswerType.multi,
      ['children', 'elders', 'pets', 'none'],
      exclusive: {'none'},
      next: (_) => 'digital',
    ),
    _Node('digital', PrepAnswerType.single, [
      'yes',
      'no',
    ], next: (_) => 'religion'),
    _Node('religion', PrepAnswerType.single, [
      'buddhist',
      'christian',
      'muslim',
      'other',
      'none',
    ], next: (_) => 'donation'),
    _Node('donation', PrepAnswerType.single, [
      'organ',
      'body',
      'no',
      'unsure',
    ], next: (_) => 'message'),
    _Node('message', PrepAnswerType.text, const [], optional: true),
  ])
    n.id: n,
};

/// Replays [answers] along the question path. Answers off the path (left
/// over from a branch the user changed) are dropped.
PrepStep preparationStep(List<PrepAnswer> answers, String lang) {
  final l = l10nFor(lang);
  final byId = {for (final a in answers) a.questionId: a};
  final kept = <PrepAnswer>[];
  String? id = _first;
  while (id != null) {
    final node = _nodes[id]!;
    final a = byId[id];
    if (a == null || !_valid(node, a)) {
      return PrepStep(
        answers: kept,
        question: _question(l, node),
        progress: kept.length / (kept.length + _remaining(id)),
      );
    }
    kept.add(a);
    id = node.next?.call(a);
  }
  return PrepStep(answers: kept, progress: 1, plan: _plan(l, kept));
}

bool _valid(_Node n, PrepAnswer a) => switch (n.type) {
  PrepAnswerType.text => n.optional || (a.text?.trim().isNotEmpty ?? false),
  PrepAnswerType.single =>
    a.optionIds.length == 1 && n.options.contains(a.optionIds.single),
  PrepAnswerType.multi =>
    a.optionIds.isNotEmpty && a.optionIds.every(n.options.contains),
};

/// Questions left from [id] (inclusive) following each node's first option.
int _remaining(String id) {
  var count = 0;
  String? cur = id;
  while (cur != null) {
    count++;
    final n = _nodes[cur]!;
    cur = n.next?.call(
      PrepAnswer(
        questionId: n.id,
        optionIds: n.options.isEmpty ? const [] : [n.options.first],
      ),
    );
  }
  return count;
}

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
        label: _optionLabel(l, o),
        exclusive: n.exclusive.contains(o),
      ),
  ],
);

String _questionText(AppLocalizations l, String id) => switch (id) {
  'trusted_person' => l.prepQTrustedPerson,
  'assets' => l.prepQAssets,
  'will' => l.prepQWill,
  'insurance' => l.prepQInsurance,
  'care_wishes' => l.prepQCareWishes,
  'dependents' => l.prepQDependents,
  'digital' => l.prepQDigital,
  'religion' => l.prepQReligion,
  'donation' => l.prepQDonation,
  _ => l.prepQMessage,
};

String? _questionHelp(AppLocalizations l, String id) => switch (id) {
  'trusted_person' => l.prepHelpTrustedPerson,
  'insurance' => l.prepHelpMulti,
  'dependents' => l.prepHelpMulti,
  'care_wishes' => l.prepHelpCareWishes,
  'digital' => l.prepHelpDigital,
  'message' => l.prepHelpMessage,
  _ => null,
};

String _optionLabel(AppLocalizations l, String o) => switch (o) {
  'spouse' => l.prepOptSpouse,
  'child' => l.prepOptChild,
  'sibling' => l.prepOptSibling,
  'friend' => l.prepOptFriend,
  'unsure' => l.prepOptUnsure,
  'yes' => l.prepOptYes,
  'no' => l.prepOptNo,
  'has_will' => l.prepOptHasWill,
  'in_progress' => l.prepOptInProgress,
  'no_will' => l.prepOptNoWill,
  'life' => l.prepOptLifeInsurance,
  'social_security' => l.prepOptSocialSecurity,
  'gov_pension' => l.prepOptGovPension,
  'none' => l.prepOptNone,
  'recorded' => l.prepOptRecorded,
  'want_to' => l.prepOptWantTo,
  'not_now' => l.prepOptNotNow,
  'children' => l.prepOptChildren,
  'elders' => l.prepOptElders,
  'pets' => l.prepOptPets,
  'buddhist' => l.prepOptBuddhist,
  'christian' => l.prepOptChristian,
  'muslim' => l.prepOptMuslim,
  'other' => l.prepOptOther,
  'organ' => l.prepOptOrgan,
  'body' => l.prepOptBody,
  _ => o,
};

List<PrepItem> _plan(AppLocalizations l, List<PrepAnswer> answers) {
  final a = {for (final x in answers) x.questionId: x};
  bool has(String q, String o) => a[q]?.has(o) ?? false;
  PrepItem item(String id, String title, String detail, [String? action]) =>
      PrepItem(id: id, title: title, detail: detail, action: action);

  return [
    item('id_documents', l.prepItemIdDocs, l.prepItemIdDocsDetail, 'documents'),
    has('trusted_person', 'unsure')
        ? item(
            'trusted_person',
            l.prepItemChoosePerson,
            l.prepItemChoosePersonDetail,
            'contacts',
          )
        : item(
            'trusted_person',
            l.prepItemTellPerson,
            l.prepItemTellPersonDetail,
            'contacts',
          ),
    if (has('assets', 'unsure'))
      item(
        'assets',
        l.prepItemListAssets,
        l.prepItemListAssetsDetail,
        'documents',
      ),
    if (has('will', 'has_will'))
      item(
        'will',
        l.prepItemWillLocation,
        l.prepItemWillLocationDetail,
        'last_will',
      )
    else if (has('will', 'in_progress') || has('will', 'no_will'))
      item('will', l.prepItemMakeWill, l.prepItemMakeWillDetail, 'last_will'),
    if (has('insurance', 'life'))
      item(
        'insurance',
        l.prepItemPolicies,
        l.prepItemPoliciesDetail,
        'insurance',
      ),
    if (has('insurance', 'social_security'))
      item(
        'social_security',
        l.prepItemSocialSecurity,
        l.prepItemSocialSecurityDetail,
        'insurance',
      ),
    if (has('insurance', 'gov_pension'))
      item('pension', l.prepItemPension, l.prepItemPensionDetail, 'documents'),
    has('care_wishes', 'recorded')
        ? item(
            'living_will',
            l.prepItemShareLivingWill,
            l.prepItemShareLivingWillDetail,
            'living_will',
          )
        : item(
            'living_will',
            l.prepItemLivingWill,
            l.prepItemLivingWillDetail,
            'living_will',
          ),
    if (has('dependents', 'children'))
      item('guardian', l.prepItemGuardian, l.prepItemGuardianDetail),
    if (has('dependents', 'elders'))
      item('elders', l.prepItemElders, l.prepItemEldersDetail),
    if (has('dependents', 'pets'))
      item('pets', l.prepItemPets, l.prepItemPetsDetail),
    if (has('digital', 'yes'))
      item('digital', l.prepItemDigital, l.prepItemDigitalDetail, 'documents'),
    item(
      'funeral',
      l.prepItemFuneral,
      has('religion', 'muslim')
          ? l.prepItemFuneralMuslimDetail
          : has('religion', 'buddhist')
          ? l.prepItemFuneralBuddhistDetail
          : l.prepItemFuneralDetail,
      'funeral',
    ),
    if (has('donation', 'organ'))
      item('donation', l.prepItemOrgan, l.prepItemOrganDetail)
    else if (has('donation', 'body'))
      item('donation', l.prepItemBody, l.prepItemBodyDetail)
    else if (has('donation', 'unsure'))
      item('donation', l.prepItemDonationTalk, l.prepItemDonationTalkDetail),
    (a['message']?.text?.trim().isNotEmpty ?? false)
        ? item(
            'message',
            l.prepItemMessageSaved,
            l.prepItemMessageSavedDetail,
            'values',
          )
        : item('message', l.prepItemMessage, l.prepItemMessageDetail, 'values'),
  ];
}
