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

  test('rejects a rep when tracking is lost', () {
    final counter = RepCounter(squat);
    run(counter, [170, 130]);
    counter.add(const {}, const Duration(seconds: 3));
    expect(counter.takeRejected(), isTrue);
    expect(counter.complete + counter.incomplete, 0);
  });

  test('counts a half squat as incomplete', () {
    final counter = RepCounter(squat);
    run(counter, [170, 130, 95, 130, 170]);
    expect(counter.incomplete, 1);
    expect(counter.complete, 0);
  });

  test('ignores a one-frame trunk spike', () {
    final counter = RepCounter(squat);
    Rep? rep;
    final trunk = [5.0, 30.0, 117.0, 32.0, 5.0];
    final knee = [170.0, 130.0, 60.0, 130.0, 170.0];
    for (var i = 0; i < knee.length; i++) {
      rep = counter.add(
              {'leftKnee': knee[i], 'leftHip': knee[i], 'trunk': trunk[i]},
              Duration(milliseconds: i * 700)) ??
          rep;
    }
    expect(rep!.maxTrunk, 30);
  });

  test('counts a push-up and flags sagging hips', () {
    final counter = RepCounter(pushUp);
    Rep? rep;
    for (final (i, elbow) in [170.0, 120.0, 80.0, 120.0, 170.0].indexed) {
      rep = counter.add({'leftElbow': elbow, 'leftHip': 135},
              Duration(milliseconds: i * 700)) ??
          rep;
    }
    expect(counter.complete, 1);
    expect(analyzeRep(rep!, pushUp).single.id, 'body_line');
  });

  test('getting up from a push-up is not a rep', () {
    final counter = RepCounter(pushUp);
    for (final (i, hip) in [170.0, 170.0, 100.0, 170.0].indexed) {
      counter.add({'leftElbow': i == 0 || i == 3 ? 170 : 80, 'leftHip': hip},
          Duration(milliseconds: i * 700));
    }
    expect(counter.complete + counter.incomplete, 0);
  });

  test('flags a shallow rep', () {
    final counter = RepCounter(squat);
    final rep = run(counter, [170, 135, 120, 135, 170]);
    expect(counter.incomplete, 1);
    expect(analyzeRep(rep!, squat).first.id, 'shallow_depth');
  });
}
