import 'dart:math';

import '../exercise_engine/exercise_definition.dart';

class Rep {
  const Rep(this.complete, this.minKnee, this.maxTrunk, this.descent,
      this.duration, this.confidence);

  final bool complete;
  final double minKnee;
  final double? maxTrunk;
  final Duration descent;
  final Duration duration;

  /// Share of frames during the rep with a visible knee and hip.
  final double confidence;
}

/// Standing -> moving -> standing. Lost tracking aborts without counting.
class RepCounter {
  RepCounter(this.exercise);

  static const Duration maxGap = Duration(seconds: 1);
  static const Duration minDuration = Duration(milliseconds: 800);

  final ExerciseDefinition exercise;
  int complete = 0;
  int incomplete = 0;
  String state = 'waiting';
  bool _rejected = false;

  /// True once after a repetition was dropped because it could not be seen.
  bool takeRejected() {
    final value = _rejected;
    _rejected = false;
    return value;
  }

  void _lose() {
    if (state == 'moving') _rejected = true;
    state = 'waiting';
  }

  Duration _start = Duration.zero;
  Duration _standing = Duration.zero;
  Duration _bottom = Duration.zero;
  Duration _seen = Duration.zero;
  double _minKnee = 180;
  double _minHip = 180;
  double? _trunk;
  int _frames = 0;
  int _valid = 0;

  /// Returns the repetition that ended on this frame, if any.
  Rep? add(Map<String, double> angles, Duration time) {
    double? mean(String joint) {
      final v = [angles['left$joint'], angles['right$joint']].nonNulls;
      return v.isEmpty ? null : v.reduce((a, b) => a + b) / v.length;
    }

    final knee = mean('Knee');
    final hip = mean('Hip');
    if (state == 'moving') _frames++;
    if (knee == null || hip == null) {
      if (time - _seen > maxGap) _lose();
      return null;
    }
    if (time - _seen > maxGap) _lose();
    _seen = time;

    if (state == 'waiting') {
      if (knee >= exercise.standingKnee) {
        state = 'ready';
        _standing = time;
      }
    } else if (state == 'ready') {
      // Time the descent from the last upright frame.
      if (knee >= exercise.standingKnee) _standing = time;
      if (knee < exercise.startKnee) {
        state = 'moving';
        _start = _standing;
        _bottom = time;
        _minKnee = knee;
        _minHip = hip;
        _trunk = angles['trunk'];
        _frames = _valid = 1;
      }
    } else {
      _valid++;
      if (knee < _minKnee) {
        _minKnee = knee;
        _bottom = time;
      }
      _minHip = min(_minHip, hip);
      final trunk = angles['trunk'];
      if (trunk != null) _trunk = max(_trunk ?? 0, trunk);
      if (knee >= exercise.standingKnee) {
        state = 'ready';
        _standing = time;
        final duration = time - _start;
        if (duration < minDuration || _minKnee > exercise.partialKnee) {
          return null;
        }
        // Too many unseen frames: do not count what was not observed.
        if (_valid / _frames < 0.7) {
          _rejected = true;
          return null;
        }
        final full = _minKnee <= exercise.depthKnee &&
            _minHip <= exercise.depthHip;
        full ? complete++ : incomplete++;
        return Rep(full, _minKnee, _trunk, _bottom - _start, duration,
            _valid / _frames);
      }
    }
    return null;
  }
}
