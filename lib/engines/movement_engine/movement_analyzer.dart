enum MovementPhase { unknown, holding, flexing, extending }

/// One finished movement in a single direction.
class MovementSegment {
  const MovementSegment(this.phase, this.range, this.duration);

  final MovementPhase phase;
  final double range; // Degrees.
  final Duration duration;
}

/// Phases from the mean knee and hip angle over time. Both a knee and a hip
/// must be visible. Hysteresis keeps jitter from flipping the direction.
class MovementAnalyzer {
  static const double threshold = 8; // Degrees, provisional.
  static const Duration holdAfter = Duration(milliseconds: 600);
  static const Duration maxGap = Duration(milliseconds: 500);

  MovementPhase phase = MovementPhase.unknown;
  MovementSegment? last;

  MovementPhase _direction = MovementPhase.unknown;
  double? _start;
  double _extreme = 0;
  Duration _startTime = Duration.zero;
  Duration _extremeTime = Duration.zero;
  Duration _seen = Duration.zero;

  void reset() {
    phase = _direction = MovementPhase.unknown;
    last = null;
    _start = null;
  }

  void add(Map<String, double> angles, Duration time) {
    final knees = [angles['leftKnee'], angles['rightKnee']].nonNulls;
    final hips = [angles['leftHip'], angles['rightHip']].nonNulls;
    if (knees.isEmpty || hips.isEmpty) {
      if (time - _seen > maxGap) reset();
      return;
    }
    double mean(Iterable<double> v) => v.reduce((a, b) => a + b) / v.length;
    final value = (mean(knees) + mean(hips)) / 2;
    if (_start == null || time - _seen > maxGap) {
      reset();
      _start = _extreme = value;
      _startTime = _extremeTime = time;
    }
    _seen = time;

    final delta = value - _extreme;
    final onward = _direction == MovementPhase.flexing && delta < -1 ||
        _direction == MovementPhase.extending && delta > 1;
    if (onward) {
      _extreme = value;
      _extremeTime = time;
      phase = _direction;
    } else if (delta.abs() >= threshold) {
      final next =
          delta < 0 ? MovementPhase.flexing : MovementPhase.extending;
      if (_direction != MovementPhase.unknown && next != _direction) {
        last = MovementSegment(
            _direction, (_extreme - _start!).abs(), _extremeTime - _startTime);
      }
      _start = _extreme;
      // After a pause, time the movement from the end of the pause.
      _startTime = phase == MovementPhase.holding ? time : _extremeTime;
      _direction = phase = next;
      _extreme = value;
      _extremeTime = time;
    } else if (time - _extremeTime >= holdAfter) {
      phase = MovementPhase.holding;
    }
  }
}
