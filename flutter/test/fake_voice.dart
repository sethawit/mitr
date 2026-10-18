import 'package:mitr/core/voice/voice_service.dart';

/// Voice without a device: [nextWords] is what the "patient" says on the
/// next listen; [spoken] collects what Mitr read aloud.
class FakeVoice implements VoiceService {
  FakeVoice({this.available = true});

  final bool available;
  String nextWords = '';
  final spoken = <String>[];

  @override
  Future<bool> init() async => available;

  @override
  Future<void> listen(
    String lang,
    void Function(String words, bool done) onWords,
  ) async {
    onWords(nextWords, false);
    onWords(nextWords, true);
  }

  @override
  Future<void> stopListening() async {}

  @override
  Future<void> speak(String text, String lang) async => spoken.add(text);

  @override
  Future<void> stopSpeaking() async {}
}
