import 'package:flutter_test/flutter_test.dart';
import 'package:zaya_ai_coach/engines/coaching_engine/voice_phrases.dart';

void main() {
  test('says the count, or only the correction when incomplete', () {
    expect(repPhrase(complete: true, count: 3), '3');
    expect(
        repPhrase(complete: false, count: 3, issueId: 'shallow_depth'),
        'انزل أكتر');
  });
}
