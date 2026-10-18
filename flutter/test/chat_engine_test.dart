import 'package:flutter_test/flutter_test.dart';
import 'package:mitr/data/mock/chat_engine.dart';
import 'package:mitr/data/mock/preparation_flow.dart';
import 'package:mitr/data/models/chat.dart';
import 'package:mitr/data/models/preparation.dart';

ChatState talk(List<ChatInput> inputs, {String lang = 'th'}) {
  var s = chatReply(const ChatState(), const ChatInput.event('start'), lang);
  for (final i in inputs) {
    s = chatReply(s, i, lang);
  }
  return s;
}

ChatInput tap(String q, List<String> o) =>
    ChatInput.answer(PrepAnswer(questionId: q, optionIds: o));

Set<String> topicsOf(ChatState s) =>
    s.slots.firstWhere((a) => a.questionId == 'topics').optionIds.toSet();

void main() {
  test('opens by asking what worries the patient', () {
    final s = talk([]);
    expect(s.messages.every((m) => m.from == ChatSender.mitr), isTrue);
    expect(s.openQuestion?.id, 'topics');
  });

  test('Thai and English worries route to the right topics', () {
    expect(detectTopics('กลัวว่าจะเจ็บปวดมากขึ้น ไม่อยากใส่ท่อช่วยหายใจ'), {
      'living_will',
    });
    expect(detectTopics('เป็นห่วงลูกสาวกับแม่'), {'loved_one'});
    expect(detectTopics('อยากจัดงานศพที่วัดใกล้บ้าน'), {'funeral'});
    expect(detectTopics("I'm scared of the pain and worried about my kids"), {
      'living_will',
      'loved_one',
    });
    expect(detectTopics('Who will close my Facebook?'), {'digital'});
  });

  test(
    'worries in their own words are answered at once, Living Will first',
    () {
      final s = talk([const ChatInput.text('กลัวทรมาน และห่วงลูก')]);
      expect(topicsOf(s), {'living_will', 'loved_one'});
      final actions = s.messages
          .expand((m) => m.cards)
          .map((c) => c.action)
          .toList();
      // The Living Will info card has no action; then its link, then the
      // therapist for the child.
      expect(actions, [null, 'open_e_living_will', 'therapist']);
    },
  );

  test('not knowing where to start offers the topics', () {
    final s = talk([const ChatInput.text('ไม่รู้จะเริ่มยังไง')]);
    expect(s.messages.last.from, ChatSender.mitr);
    expect(s.openQuestion?.id, 'topics');
    expect(s.slots.any((a) => a.questionId == 'topics'), isFalse);
  });

  test('Living Will loop: explain, link, ask on return, mark it made', () {
    var s = talk([
      const ChatInput.text('I worry about the pain'),
      tap('lw_status', ['never_heard']),
    ]);
    final cards = s.messages.expand((m) => m.cards).map((c) => c.action);
    expect(cards, contains('open_e_living_will'));

    s = chatReply(s, const ChatInput.event('returned'), 'en');
    expect(s.openQuestion?.id, 'lw_done');
    s = chatReply(s, tap('lw_done', ['yes']), 'en');
    expect(s.slots.firstWhere((a) => a.questionId == 'lw_status').optionIds, [
      'made',
    ]);
    // A second return does not ask again.
    final again = chatReply(s, const ChatInput.event('returned'), 'en');
    expect(again.messages.length, s.messages.length);
  });

  test('typed words that match an offered answer count as that answer', () {
    final s = talk([
      const ChatInput.text('ห่วงคนในครอบครัว'),
      const ChatInput.text('ห่วงลูกที่สุดค่ะ'),
    ]);
    expect(s.slots.firstWhere((a) => a.questionId == 'loved_one').optionIds, [
      'child',
    ]);
    final therapist = s.messages
        .expand((m) => m.cards)
        .where((c) => c.action == 'therapist');
    expect(therapist, isNotEmpty);
  });

  test('a finished conversation shows the same plan the planner builds', () {
    final s = talk([
      const ChatInput.text('งานศพ'),
      tap('religion', ['muslim']),
      tap('readiness', ['started']),
    ]);
    expect(s.done, isTrue);
    final planCard = s.messages.last.cards.single;
    expect(planCard.kind, ChatCardKind.plan);
    final expected = preparationStep(s.slots, 'th').plan.map((i) => i.id);
    expect(planCard.items.map((i) => i.id), expected);
    expect(
      s.messages.expand((m) => m.cards).map((c) => c.action),
      contains('funeral'),
    );
  });

  test('round-trips through JSON', () {
    final s = talk([
      const ChatInput.text('pain'),
      tap('lw_status', ['made']),
    ], lang: 'en');
    final back = ChatState.fromJson(s.toJson());
    expect(back.messages.length, s.messages.length);
    expect(back.openQuestion?.id, s.openQuestion?.id);
    expect(
      back.slots.map((a) => a.questionId),
      s.slots.map((a) => a.questionId),
    );
  });

  test("Mali's demo script gets the scripted answers, in order", () {
    var s = chatReply(const ChatState(), const ChatInput.event('start'), 'en');
    String reply(String text) {
      final before = s.messages.length;
      s = chatReply(s, ChatInput.text(text), 'en');
      return s.messages
          .skip(before)
          .where((m) => m.from == ChatSender.mitr)
          .map((m) => m.text)
          .join(' | ');
    }

    expect(
      reply(
        'Mitr, how can I avoid prolonged suffering and preserve my dignity?',
      ),
      'Your care team can help manage pain. A living will records your '
      'treatment wishes, and I can help you prepare one.',
    );
    expect(
      s.messages.last.cards.map((c) => c.action),
      contains('open_e_living_will'),
    );

    expect(
      reply("Can I arrange emotional support for my daughter after I'm gone?"),
      'Yes. You can reserve sessions with an experienced child grief '
      "therapist, so she has support whenever she's ready.",
    );
    expect(s.messages.last.cards.single.action, 'therapist');

    expect(
      reply(
        "Thank you, Mitr. That's a relief. Can you also help plan my "
        'funeral within my budget, with flowers I love?',
      ),
      "Of course. I'll help you find the right funeral provider.",
    );
    expect(s.messages.last.cards.single.action, 'funeral');
  });

  test('the same script in Thai', () {
    var s = chatReply(const ChatState(), const ChatInput.event('start'), 'th');
    s = chatReply(
      s,
      const ChatInput.text(
        'มิตร ฉันจะไม่ต้องทรมานนาน และรักษาศักดิ์ศรีได้อย่างไร',
      ),
      'th',
    );
    expect(
      s.messages.last.text,
      startsWith('ทีมแพทย์ช่วยดูแลเรื่องความเจ็บปวด'),
    );
    s = chatReply(
      s,
      const ChatInput.text('ฉันจองคนดูแลใจให้ลูกสาวไว้หลังฉันจากไปได้ไหม'),
      'th',
    );
    expect(s.messages.last.text, contains('ลูกสาว'));
    s = chatReply(
      s,
      const ChatInput.text(
        'ขอบคุณนะ ช่วยวางแผนงานศพในงบที่มี กับดอกไม้ที่ฉันชอบได้ไหม',
      ),
      'th',
    );
    expect(s.messages.last.text, startsWith('ได้เลยค่ะ'));
  });
}
