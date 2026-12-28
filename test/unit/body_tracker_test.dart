import 'package:flutter_test/flutter_test.dart';
import 'package:zaya_ai_coach/engines/body_tracking/body_tracker.dart';
import 'package:zaya_ai_coach/engines/pose_engine/pose_estimator.dart';

Landmark at(double x, int ms, [double presence = 1]) => Landmark(
    'leftKnee', x, 0, 0, presence, Duration(milliseconds: ms));

void main() {
  test('skips a single jump but follows a persistent one', () {
    final tracker = BodyTracker()..update([at(100, 0)], 1000);
    expect(tracker.update([at(900, 50)], 1000).landmarks, isEmpty);
    expect(tracker.update([at(900, 100)], 1000).landmarks.single.x, 900);
  });

  test('drops low-confidence joints', () {
    expect(BodyTracker().update([at(1, 0, 0.2)], 1000).landmarks, isEmpty);
  });
}
