import 'package:flutter_test/flutter_test.dart';
import 'package:zaya_ai_coach/engines/exercise_engine/exercise_definition.dart';
import 'package:zaya_ai_coach/integration/future_zaya_adapter/coach_session.dart';

void main() {
  test('warns instead of judging when nothing is visible', () {
    final session = CoachSession(squat)
      ..update(const [], width: 480, height: 640, time: Duration.zero);
    expect(session.message, contains('not fully visible'));
    expect(session.history, isEmpty);
  });
}
