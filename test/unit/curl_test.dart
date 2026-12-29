import 'package:flutter_test/flutter_test.dart';
import 'package:zaya_ai_coach/engines/exercise_engine/exercise_definition.dart';
import 'package:zaya_ai_coach/engines/form_analysis/form_analyzer.dart';
import 'package:zaya_ai_coach/engines/repetition_engine/rep_counter.dart';

void main() {
  test('counts a curl without visible hips and flags elbow drift', () {
    final counter = RepCounter(bicepsCurl);
    Rep? rep;
    for (final (i, elbow) in [160.0, 100.0, 50.0, 100.0, 160.0].indexed) {
      rep = counter.add({'leftElbow': elbow, 'leftShoulder': 60},
              Duration(milliseconds: i * 700)) ??
          rep;
    }
    expect(counter.complete, 1);
    expect(analyzeRep(rep!, bicepsCurl).single.id, 'elbow_drift');
  });
}
