import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Talking with Mitr by voice, on the device only: speech recognition for
/// the patient, text-to-speech for Mitr's replies. No audio leaves the
/// phone.
abstract class VoiceService {
  /// Whether this device can recognise speech (asks for permission once).
  Future<bool> init();

  /// Calls [onWords] with the words so far; `done` is true for the last
  /// call of this listen.
  Future<void> listen(
    String lang,
    void Function(String words, bool done) onWords,
  );
  Future<void> stopListening();

  Future<void> speak(String text, String lang);
  Future<void> stopSpeaking();
}

String _locale(String lang) => lang == 'en' ? 'en-US' : 'th-TH';

class DeviceVoiceService implements VoiceService {
  final _stt = SpeechToText();
  final _tts = FlutterTts();
  bool? _ready;

  @override
  Future<bool> init() async {
    try {
      return _ready ??= await _stt.initialize();
    } catch (_) {
      return _ready = false;
    }
  }

  @override
  Future<void> listen(
    String lang,
    void Function(String words, bool done) onWords,
  ) async {
    if (!await init()) return;
    await _stt.listen(
      onResult: (SpeechRecognitionResult r) =>
          onWords(r.recognizedWords, r.finalResult),
      // ignore: deprecated_member_use
      localeId: _locale(lang).replaceAll('-', '_'),
      listenOptions: SpeechListenOptions(
        listenMode: ListenMode.dictation,
        partialResults: true,
      ),
    );
  }

  @override
  Future<void> stopListening() => _stt.stop();

  @override
  Future<void> speak(String text, String lang) async {
    try {
      await _tts.stop();
      await _tts.setLanguage(_locale(lang));
      await _tts.setSpeechRate(0.45);
      await _tts.speak(text);
    } catch (_) {
      // No voice for this language on the device: the text is still shown.
    }
  }

  @override
  Future<void> stopSpeaking() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}

/// Overridden in tests with a fake.
final voiceServiceProvider = Provider<VoiceService>(
  (ref) => DeviceVoiceService(),
);
