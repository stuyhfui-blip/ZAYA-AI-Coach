import 'package:flutter_tts/flutter_tts.dart';

/// Speaks Arabic with the phone's own speech engine.
class VoiceCoach {
  final FlutterTts _tts = FlutterTts();

  /// False when the phone has no Arabic voice installed.
  Future<bool> initialize() async {
    final available = await _tts.isLanguageAvailable('ar') == true;
    if (available) await _tts.setLanguage('ar');
    return available;
  }

  /// A newer event replaces whatever is still being said.
  Future<void> say(String text) async {
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> stop() => _tts.stop();
}
