import 'dart:math';

import '../pose_engine/pose_estimator.dart';

/// Angles are 2D projections on the image plane, in degrees. They are only
/// accurate when the limb moves roughly parallel to the camera sensor.
double? angleAt(Landmark? a, Landmark? vertex, Landmark? c) {
  if (a == null || vertex == null || c == null) return null;
  final u = Point(a.x - vertex.x, a.y - vertex.y);
  final v = Point(c.x - vertex.x, c.y - vertex.y);
  if (u.magnitude == 0 || v.magnitude == 0) return null;
  final cos = (u.x * v.x + u.y * v.y) / (u.magnitude * v.magnitude);
  return acos(cos.clamp(-1.0, 1.0)) * 180 / pi;
}

const Map<String, (String, String, String)> _joints = {
  'Elbow': ('Shoulder', 'Elbow', 'Wrist'),
  'Shoulder': ('Elbow', 'Shoulder', 'Hip'),
  'Hip': ('Shoulder', 'Hip', 'Knee'),
  'Knee': ('Hip', 'Knee', 'Ankle'),
  'Ankle': ('Knee', 'Ankle', 'FootIndex'),
};

/// Only measurable angles are returned, keyed like `leftKnee` or `trunk`.
/// Pass confidence-filtered landmarks (the BodyTracker output).
Map<String, double> jointAngles(List<Landmark> landmarks) {
  final p = {for (final l in landmarks) l.id: l};
  final out = <String, double>{};
  for (final side in ['left', 'right']) {
    for (final MapEntry(:key, value: (a, b, c)) in _joints.entries) {
      final angle = angleAt(p['$side$a'], p['$side$b'], p['$side$c']);
      if (angle != null) out['$side$key'] = angle;
    }
  }
  final ls = p['leftShoulder'];
  final rs = p['rightShoulder'];
  final lh = p['leftHip'];
  final rh = p['rightHip'];
  if (ls != null && rs != null && lh != null && rh != null) {
    final dx = (ls.x + rs.x - lh.x - rh.x) / 2;
    final dy = (lh.y + rh.y - ls.y - rs.y) / 2;
    // 0 is upright; image y grows downwards.
    if (dx != 0 || dy != 0) out['trunk'] = atan2(dx.abs(), dy) * 180 / pi;
  }
  return out;
}

/// Range of motion and angular velocity of one angle over time.
class AngleStats {
  double? min;
  double? max;
  double? velocity; // Degrees per second.
  double? _last;
  Duration? _time;

  double get range => (max ?? 0) - (min ?? 0);

  void add(double value, Duration time) {
    final last = _last;
    final before = _time;
    velocity = last != null &&
            before != null &&
            time > before &&
            time - before <= const Duration(milliseconds: 500)
        ? (value - last) * 1e6 / (time - before).inMicroseconds
        : null;
    min = min == null || value < min! ? value : min;
    max = max == null || value > max! ? value : max;
    _last = value;
    _time = time;
  }
}
