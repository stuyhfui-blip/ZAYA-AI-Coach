import 'package:flutter_test/flutter_test.dart';
import 'package:zaya_ai_coach/engines/exercise_engine/exercise_definition.dart';
import 'package:zaya_ai_coach/engines/repetition_engine/rep_counter.dart';

void main() {
  test('separates a full raise from a low one', () {
    final counter = RepCounter(lateralRaise);
    var ms = 0;
    for (final angle in [15.0, 60.0, 90.0, 60.0, 15.0, 50.0, 62.0, 15.0]) {
      counter.add(
          {'leftShoulder': angle}, Duration(milliseconds: ms += 700));
    }
    expect(counter.complete, 1);
    expect(counter.incomplete, 1);
  });
}
