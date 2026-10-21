import 'json.dart';

/// How a preparation question is answered.
enum PrepAnswerType {
  single,
  multi,
  text;

  static PrepAnswerType fromName(String? n) =>
      values.firstWhere((v) => v.name == n, orElse: () => single);
}

class PrepOption {
  const PrepOption({
    required this.id,
    required this.label,
    this.exclusive = false,
  });

  final String id;
  final String label;

  /// Selecting it clears the other options of a multi question (e.g. "none").
  final bool exclusive;

  factory PrepOption.fromJson(Map<String, dynamic> j) => PrepOption(
    id: j['id'] as String,
    label: j['label'] as String? ?? j['id'] as String,
    exclusive: j['exclusive'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'exclusive': exclusive,
  };
}

/// One question in the "prepare for when I am gone" flow. The backend owns
/// the question set and decides the next question from earlier answers.
class PrepQuestion {
  const PrepQuestion({
    required this.id,
    required this.type,
    required this.text,
    this.help,
    this.options = const [],
    this.optional = false,
  });

  final String id;
  final PrepAnswerType type;
  final String text;
  final String? help;
  final List<PrepOption> options;
  final bool optional;

  factory PrepQuestion.fromJson(Map<String, dynamic> j) => PrepQuestion(
    id: j['id'] as String,
    type: PrepAnswerType.fromName(j['type'] as String?),
    text: j['text'] as String? ?? '',
    help: j['help'] as String?,
    options: [
      for (final o in (j['options'] as List? ?? const []))
        PrepOption.fromJson(o as Map<String, dynamic>),
    ],
    optional: j['optional'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'text': text,
    'help': help,
    'options': options.map((o) => o.toJson()).toList(),
    'optional': optional,
  };
}

class PrepAnswer {
  const PrepAnswer({
    required this.questionId,
    this.optionIds = const [],
    this.text,
  });

  final String questionId;
  final List<String> optionIds;
  final String? text;

  bool has(String optionId) => optionIds.contains(optionId);

  factory PrepAnswer.fromJson(Map<String, dynamic> j) => PrepAnswer(
    questionId: j['questionId'] as String,
    optionIds: stringList(j['optionIds']),
    text: j['text'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'questionId': questionId,
    'optionIds': optionIds,
    if (text != null) 'text': text,
  };
}

/// One thing to prepare, produced from the answers.
class PrepItem {
  const PrepItem({
    required this.id,
    required this.title,
    required this.detail,
    this.action,
  });

  final String id;
  final String title;
  final String detail;

  /// Where the app can help: `living_will`, `funeral`, `documents`,
  /// `message`, `family`, or `service:<kind>` (we contact the patient).
  /// Unknown or null shows no button.
  final String? action;

  factory PrepItem.fromJson(Map<String, dynamic> j) => PrepItem(
    id: j['id'] as String,
    title: j['title'] as String? ?? '',
    detail: j['detail'] as String? ?? '',
    action: j['action'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'detail': detail,
    'action': action,
  };
}

/// The backend's reply to the answers so far: the next question, or the
/// finished plan when [question] is null.
class PrepStep {
  const PrepStep({
    required this.answers,
    required this.progress,
    this.question,
    this.plan = const [],
    this.summary,
  });

  /// Answers the backend kept: the ones on the current question path.
  final List<PrepAnswer> answers;
  final PrepQuestion? question;

  /// 0..1, the backend's estimate.
  final double progress;
  final List<PrepItem> plan;

  /// One line about the plan as a whole, shown above it.
  final String? summary;

  bool get isDone => question == null;

  factory PrepStep.fromJson(Map<String, dynamic> j) => PrepStep(
    answers: [
      for (final a in (j['answers'] as List? ?? const []))
        PrepAnswer.fromJson(a as Map<String, dynamic>),
    ],
    question: j['question'] is Map<String, dynamic>
        ? PrepQuestion.fromJson(j['question'] as Map<String, dynamic>)
        : null,
    progress: (j['progress'] as num?)?.toDouble() ?? 0,
    plan: [
      for (final i in (j['plan'] as List? ?? const []))
        PrepItem.fromJson(i as Map<String, dynamic>),
    ],
    summary: j['summary'] as String?,
  );
}

/// The plan a signed-up patient keeps, ordered by priority. Reviewed every
/// [renewYears] years.
class CarePlan {
  const CarePlan({
    required this.items,
    required this.answers,
    required this.createdAt,
    this.done = const {},
    this.summary,
  });

  static const renewYears = 5;

  final List<PrepItem> items;
  final List<PrepAnswer> answers;
  final DateTime createdAt;

  /// Ids of [items] the patient finished.
  final Set<String> done;
  final String? summary;

  DateTime get renewAt =>
      DateTime(createdAt.year + renewYears, createdAt.month, createdAt.day);

  /// Within three months of [renewAt], or past it.
  bool renewDue(DateTime now) =>
      !now.isBefore(renewAt.subtract(const Duration(days: 90)));

  List<PrepItem> get remaining =>
      items.where((i) => !done.contains(i.id)).toList();

  bool isDone(String itemId) => done.contains(itemId);

  CarePlan copyWith({Set<String>? done, DateTime? createdAt}) => CarePlan(
    items: items,
    answers: answers,
    createdAt: createdAt ?? this.createdAt,
    done: done ?? this.done,
    summary: summary,
  );

  factory CarePlan.fromJson(Map<String, dynamic> j) => CarePlan(
    items: [
      for (final i in (j['items'] as List? ?? const []))
        PrepItem.fromJson(i as Map<String, dynamic>),
    ],
    answers: [
      for (final a in (j['answers'] as List? ?? const []))
        PrepAnswer.fromJson(a as Map<String, dynamic>),
    ],
    createdAt: parseDate(j['createdAt']) ?? DateTime.now(),
    done: stringList(j['done']).toSet(),
    summary: j['summary'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'items': items.map((i) => i.toJson()).toList(),
    'answers': answers.map((a) => a.toJson()).toList(),
    'createdAt': dateToJson(createdAt),
    'done': done.toList(),
    'summary': summary,
  };
}

/// Where the person's Living Will stands, as far as Mitr can know.
/// `not_started`, `opened_official_site` or `user_reported_complete`; Mitr
/// cannot see the official record, so nothing here is verified.
class LivingWillState {
  const LivingWillState({this.status = 'not_started', this.openedAt});

  final String status;
  final DateTime? openedAt;

  factory LivingWillState.fromJson(Map<String, dynamic> j) => LivingWillState(
    status: j['status'] as String? ?? 'not_started',
    openedAt: parseDate(j['openedAt']),
  );
}
