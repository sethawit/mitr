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

  /// Where the app can help: `values`, `living_will`, `funeral`, `contacts`,
  /// `documents`, `insurance`, `last_will`. Unknown or null shows no button.
  final String? action;

  factory PrepItem.fromJson(Map<String, dynamic> j) => PrepItem(
    id: j['id'] as String,
    title: j['title'] as String? ?? '',
    detail: j['detail'] as String? ?? '',
    action: j['action'] as String?,
  );
}

/// The backend's reply to the answers so far: the next question, or the
/// finished plan when [question] is null.
class PrepStep {
  const PrepStep({
    required this.answers,
    required this.progress,
    this.question,
    this.plan = const [],
  });

  /// Answers the backend kept: the ones on the current question path.
  final List<PrepAnswer> answers;
  final PrepQuestion? question;

  /// 0..1, the backend's estimate.
  final double progress;
  final List<PrepItem> plan;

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
  );
}
