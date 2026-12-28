import 'package:flutter_test/flutter_test.dart';
import 'package:zaya_ai_coach/engines/exercise_engine/exercise_definition.dart';
import 'package:zaya_ai_coach/engines/form_analysis/form_analyzer.dart';
import 'package:zaya_ai_coach/engines/repetition_engine/rep_counter.dart';

void main() {
  Rep? run(RepCounter counter, List<double> angles) {
    Rep? rep;
    for (var i = 0; i < angles.length; i++) {
      rep = counter.add({'leftKnee': angles[i], 'leftHip': angles[i]},
              Duration(milliseconds: i * 700)) ??
          rep;
    }
    return rep;
  }

  test('counts a deep rep once', () {
    final counter = RepCounter(squat);
    final rep = run(counter, [170, 130, 60, 130, 170, 170]);
    expect(counter.complete, 1);
    expect(analyzeRep(rep!, squat), isEmpty);
  });

  test('counts a half squat as incomplete', () {
    final counter = RepCounter(squat);
    run(counter, [170, 130, 95, 130, 170]);
    expect(counter.incomplete, 1);
    expect(counter.complete, 0);
  });

  test('rejects a rep when tracking is lost', () {
    final counter = RepCounter(squat);
    run(counter, [170, 130]);
    counter.add(const {}, const Duration(seconds: 3));
    expect(counter.takeRejected(), isTrue);
    expect(counter.complete + counter.incomplete, 0);
  });

  test('flags a shallow rep', () {
    final counter = RepCounter(squat);
    final rep = run(counter, [170, 135, 120, 135, 170]);
    expect(counter.incomplete, 1);
    expect(analyzeRep(rep!, squat).first.id, 'shallow_depth');
  });
}
