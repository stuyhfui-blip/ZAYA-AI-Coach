import 'package:flutter_tts/flutter_tts.dart';

/// Speaks Arabic with the phone's own speech engine.
class VoiceCoach {
  final FlutterTts _tts = FlutterTts();
  String _language = 'none';
  String _error = 'none';

  /// False when the phone has no Arabic voice.
  Future<bool> initialize() async {
    _tts.setErrorHandler((message) => _error = '$message');
    for (final code in ['ar-EG', 'ar-SA', 'ar']) {
      if (await _tts.isLanguageAvailable(code) == true) {
        await _tts.setLanguage(code);
        await _tts.setVolume(1);
        _language = code;
        return true;
      }
    }
    return false;
  }

  /// A newer event replaces whatever is still being said.
  Future<void> say(String text) async {
    lastSaid = '$text (sending)';
    // Android's speak already flushes the queue, so no stop() first.
    final result = await _tts.speak(text);
    lastSaid = '$text (result $result, error $_error)';
  }

  /// Shown on screen so a silent phone can be diagnosed.
  String lastSaid = 'nothing yet';

  /// Says a test phrase and describes what the engine reported.
  Future<String> test() async {
    await _tts.stop();
    final engine = await _tts.getDefaultEngine;
    final result = await _tts.speak('تجربة الصوت. واحد، اتنين، تلاتة');
    // Errors arrive asynchronously.
    await Future<void>.delayed(const Duration(seconds: 2));
    return 'Engine: $engine\nLanguage: $_language\n'
        'Speak result: $result\nError: $_error';
  }

  Future<void> stop() => _tts.stop();
}
