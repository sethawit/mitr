import 'json.dart';

/// The categories a patient can share with a family member.
const shareCategories = [
  'plan',
  'documents',
  'vault',
  'funeral',
  'therapy',
  'tasks',
  'legacy',
  'policies',
];

/// Work the family shares: from the after-loss checklist or added by hand.
/// What someone can ask the circle for.
const helpCategories = [
  'transport',
  'meals',
  'errands',
  'visiting',
  'paperwork',
  'other',
];

class CareTask {
  const CareTask({
    required this.id,
    required this.title,
    required this.detail,
    required this.category,
    required this.status,
    required this.fromChecklist,
    this.assignee,
    this.helpersNeeded = 1,
    this.helpers = const [],
    this.dueOn,
    this.place,
    this.placeHidden = false,
    this.doneBy,
    this.doneAt,
    this.createdBy = '',
  });

  final String id;
  final String title;
  final String detail;

  /// One of [helpCategories] for help requests; older tasks may also be
  /// `care`, `funeral`, `admin`, `legacy` or `claim`.
  final String category;

  /// Where, when the viewer may know: managers and whoever has it.
  final String? place;

  /// There is a place, kept from this viewer until they take it on.
  final bool placeHidden;

  /// A family member id, `patient`, or null when nobody has it yet. Always
  /// null on a request for several helpers; [helpers] holds who said yes.
  final String? assignee;
  final int helpersNeeded;
  final List<String> helpers;
  final DateTime? dueOn;

  /// `todo`, `done` or `cancelled`.
  final String status;
  final bool fromChecklist;
  final String createdBy;
  final String? doneBy;
  final DateTime? doneAt;

  bool get isDone => status == 'done';
  bool get isOpen => status == 'todo';
  bool get shared => helpersNeeded > 1;

  /// Who has taken it on, whichever kind of request it is.
  List<String> get holders => shared ? helpers : [?assignee];
  bool get full => holders.length >= helpersNeeded;

  bool overdue(DateTime now) => isOpen && dueOn != null && dueOn!.isBefore(now);

  factory CareTask.fromJson(Map<String, dynamic> j) => CareTask(
    id: j['id'] as String,
    title: j['title'] as String? ?? '',
    detail: j['detail'] as String? ?? '',
    category: j['category'] as String? ?? 'other',
    assignee: j['assignee'] as String?,
    helpersNeeded: j['helpersNeeded'] as int? ?? 1,
    helpers: [...?(j['helpers'] as List?)?.cast<String>()],
    dueOn: parseDate(j['dueOn']),
    place: j['place'] as String?,
    placeHidden: j['placeHidden'] as bool? ?? false,
    status: j['status'] as String? ?? 'todo',
    fromChecklist: j['fromChecklist'] as bool? ?? false,
    createdBy: j['createdBy'] as String? ?? '',
    doneBy: j['doneBy'] as String?,
    doneAt: parseDate(j['doneAt']),
  );
}

class ActivityItem {
  const ActivityItem({
    required this.actor,
    required this.kind,
    required this.text,
    required this.at,
  });

  final String actor;
  final String kind;
  final String text;
  final DateTime at;

  factory ActivityItem.fromJson(Map<String, dynamic> j) => ActivityItem(
    actor: j['actor'] as String? ?? '',
    kind: j['kind'] as String? ?? '',
    text: j['text'] as String? ?? '',
    at: parseDate(j['at']) ?? DateTime.now(),
  );
}

/// One step of the case after a verified passing.
class CaseStep {
  const CaseStep({required this.key, this.doneAt});

  /// `verified`, `transport`, `venue`, `services`, `paperwork`, `closed`.
  final String key;
  final DateTime? doneAt;

  factory CaseStep.fromJson(Map<String, dynamic> j) =>
      CaseStep(key: j['key'] as String, doneAt: parseDate(j['doneAt']));
}

/// The patient's wishes in their own terms, by area.
class Wishes {
  const Wishes({this.lists = const {}, this.approvedAt, this.source});

  static const keys = ['care', 'funeral', 'people', 'practical', 'messages'];

  final Map<String, List<String>> lists;
  final DateTime? approvedAt;

  /// `ai` or `rules`, for a draft.
  final String? source;

  bool get isEmpty => lists.values.every((l) => l.isEmpty);

  factory Wishes.fromJson(Map<String, dynamic> j) => Wishes(
    lists: {
      for (final k in keys)
        k: stringList((j['wishes'] as Map<String, dynamic>? ?? const {})[k]),
    },
    approvedAt: parseDate(j['approvedAt']),
    source: j['source'] as String?,
  );

  Map<String, dynamic> toJson() => {for (final k in keys) k: lists[k] ?? []};
}

/// An entry in LifeVault: a policy, an account, an asset.
class VaultItem {
  const VaultItem({
    required this.id,
    required this.kind,
    required this.title,
    this.provider = '',
    this.reference = '',
    this.instructions = '',
    this.release = 'after_passing',
  });

  /// `insurance`, `bank`, `property`, `vehicle`, `investment`, `digital`,
  /// `other`.
  final String kind;
  final String id;
  final String title;
  final String provider;
  final String reference;
  final String instructions;

  /// `now` or `after_passing`.
  final String release;

  factory VaultItem.fromJson(Map<String, dynamic> j) => VaultItem(
    id: j['id'] as String,
    kind: j['kind'] as String? ?? 'other',
    title: j['title'] as String? ?? '',
    provider: j['provider'] as String? ?? '',
    reference: j['reference'] as String? ?? '',
    instructions: j['instructions'] as String? ?? '',
    release: j['release'] as String? ?? 'after_passing',
  );

  Map<String, dynamic> toJson() => {
    'kind': kind,
    'title': title,
    'provider': provider,
    'reference': reference,
    'instructions': instructions,
    'release': release,
  };
}

class Memory {
  const Memory({
    required this.id,
    required this.author,
    required this.text,
    required this.at,
  });

  final String id;
  final String author;
  final String text;
  final DateTime at;

  factory Memory.fromJson(Map<String, dynamic> j) => Memory(
    id: j['id'] as String,
    author: j['author'] as String? ?? '',
    text: j['text'] as String? ?? '',
    at: parseDate(j['at']) ?? DateTime.now(),
  );
}

/// A remembrance page; public only once the family publishes it.
class Memorial {
  const Memorial({
    required this.slug,
    required this.title,
    required this.story,
    required this.published,
    this.memories = const [],
  });

  final String slug;
  final String title;
  final String story;
  final bool published;
  final List<Memory> memories;

  factory Memorial.fromJson(Map<String, dynamic> j) => Memorial(
    slug: j['slug'] as String? ?? '',
    title: j['title'] as String? ?? '',
    story: j['story'] as String? ?? '',
    published: j['published'] as bool? ?? false,
    memories: [
      for (final m in (j['memories'] as List? ?? const []))
        Memory.fromJson(m as Map<String, dynamic>),
    ],
  );
}

/// A last message written for this family member, released after the
/// passing was verified.
class ReleasedMessage {
  const ReleasedMessage({
    required this.id,
    required this.body,
    this.releasedAt,
  });

  final String id;
  final String body;
  final DateTime? releasedAt;

  factory ReleasedMessage.fromJson(Map<String, dynamic> j) => ReleasedMessage(
    id: j['id'] as String,
    body: j['body'] as String? ?? '',
    releasedAt: parseDate(j['releasedAt']),
  );
}

/// Something the person should know; text arrives in their language.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.text,
    required this.read,
    required this.at,
    this.link,
  });

  final String id;
  final String text;
  final bool read;
  final DateTime at;
  final String? link;

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
    id: j['id'] as String,
    text: j['text'] as String? ?? '',
    read: j['read'] as bool? ?? false,
    at: parseDate(j['at']) ?? DateTime.now(),
    link: j['link'] as String?,
  );
}

typedef Source = ({String id, String title});

/// A reviewed article from the assistant's library.
typedef Article = ({String title, String body, String source, String reviewed});

/// One question and Mitr's answer.
class AssistantTurn {
  const AssistantTurn({
    required this.question,
    required this.answer,
    this.sources = const [],
    this.refused = false,
  });

  final String question;
  final String answer;
  final List<Source> sources;
  final bool refused;

  factory AssistantTurn.fromJson(String question, Map<String, dynamic> j) =>
      AssistantTurn(
        question: question,
        answer: j['answer'] as String? ?? '',
        refused: j['refused'] as bool? ?? false,
        sources: [
          for (final s in j['sources'] as List? ?? const [])
            (
              id: (s as Map)['id'] as String,
              title: s['title'] as String? ?? '',
            ),
        ],
      );
}
