import 'package:flutter_test/flutter_test.dart';
import 'package:zaya_ai_coach/engines/biomechanics/joint_angles.dart';
import 'package:zaya_ai_coach/engines/pose_engine/pose_estimator.dart';

Landmark at(String id, double x, double y) =>
    Landmark(id, x, y, 0, 1, Duration.zero);

void main() {
  test('measures a right angle and skips missing joints', () {
    final angles = jointAngles([
      at('leftHip', 0, 0),
      at('leftKnee', 0, 10),
      at('leftAnkle', 10, 10),
    ]);
    expect(angles['leftKnee'], closeTo(90, 0.001));
    expect(angles.containsKey('rightKnee'), isFalse);
  });

  test('tracks range and velocity', () {
    final stats = AngleStats()
      ..add(90, Duration.zero)
      ..add(120, const Duration(milliseconds: 100));
    expect(stats.range, 30);
    expect(stats.velocity, closeTo(300, 0.001));
  });
}
