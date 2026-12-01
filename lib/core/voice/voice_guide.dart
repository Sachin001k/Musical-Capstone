import 'package:flutter_tts/flutter_tts.dart';

/// Spoken guidance for users who cannot read (SW-F11).
abstract interface class VoiceGuide {
  Future<void> speak(String text, {required String languageCode});
  Future<void> stop();
}

class TtsVoiceGuide implements VoiceGuide {
  TtsVoiceGuide([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;

  static const _ttsLocales = {'ta': 'ta-IN', 'hi': 'hi-IN', 'en': 'en-IN'};

  @override
  Future<void> speak(String text, {required String languageCode}) async {
    try {
      await _tts.stop();
      await _tts.setLanguage(_ttsLocales[languageCode] ?? 'en-IN');
      await _tts.setSpeechRate(0.45);
      await _tts.speak(text);
    } catch (_) {
      // No TTS engine / language pack on this phone: stay silent, never crash.
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}

class SilentVoiceGuide implements VoiceGuide {
  @override
  Future<void> speak(String text, {required String languageCode}) async {}

  @override
  Future<void> stop() async {}
}
