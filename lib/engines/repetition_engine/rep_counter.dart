import 'dart:math';

import '../exercise_engine/exercise_definition.dart';

class Rep {
  const Rep(this.complete, this.minAngle, this.maxTrunk, this.descent,
      this.duration, this.confidence,
      [this.minHip = 180, this.shoulder]);

  /// Upper arm drift: 80th percentile, so single spikes are ignored.
  final double? shoulder;

  final double minHip;

  final bool complete;
  final double minAngle;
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
  double _minAngle = 180;
  double _minHip = 180;
  double? _trunk;
  final List<double> _shoulders = [];
  final List<double> _recentTrunk = [];

  /// Median of three samples, so one bad frame cannot set the maximum.
  void _addTrunk(double? value) {
    // Beyond horizontal the skeleton has flipped; it is not a real lean.
    if (value == null || value > 90) return;
    _recentTrunk.add(value);
    if (_recentTrunk.length > 3) _recentTrunk.removeAt(0);
    if (_recentTrunk.length < 3) return;
    final median = ([..._recentTrunk]..sort())[1];
    _trunk = max(_trunk ?? 0, median);
  }
  int _frames = 0;
  int _valid = 0;

  /// Returns the repetition that ended on this frame, if any.
  Rep? add(Map<String, double> angles, Duration time) {
    double? mean(String joint) {
      final v = [angles['left$joint'], angles['right$joint']].nonNulls;
      return v.isEmpty ? null : v.reduce((a, b) => a + b) / v.length;
    }

    final raw = mean(exercise.joint);
    final knee = raw != null && exercise.raises ? 180 - raw : raw;
    final hip = mean('Hip') ?? (exercise.needsHip ? null : 180.0);
    final shoulder = mean('Shoulder');
    if (state == 'moving') _frames++;
    if (knee == null || hip == null) {
      if (time - _seen > maxGap) _lose();
      return null;
    }
    if (time - _seen > maxGap) _lose();
    _seen = time;

    if (state == 'waiting') {
      if (knee >= exercise.topAngle) {
        state = 'ready';
        _standing = time;
      }
    } else if (state == 'ready') {
      // Time the descent from the last upright frame.
      if (knee >= exercise.topAngle) _standing = time;
      if (knee < exercise.startAngle) {
        state = 'moving';
        _start = _standing;
        _bottom = time;
        _minAngle = knee;
        _minHip = hip;
        _trunk = null;
        _shoulders.clear();
        _recentTrunk.clear();
        _addTrunk(angles['trunk']);
        _frames = _valid = 1;
      }
    } else {
      // Getting up or kneeling is not a repetition.
      final abort = exercise.abortHip;
      if (abort != null && hip < abort) {
        state = 'waiting';
        return null;
      }
      _valid++;
      if (shoulder != null) _shoulders.add(shoulder);
      if (knee < _minAngle) {
        _minAngle = knee;
        _bottom = time;
      }
      _minHip = min(_minHip, hip);
      _addTrunk(angles['trunk']);
      if (knee >= exercise.topAngle) {
        state = 'ready';
        _standing = time;
        final duration = time - _start;
        if (duration < minDuration || _minAngle > exercise.partialAngle) {
          return null;
        }
        // Too many unseen frames: do not count what was not observed.
        if (_valid / _frames < 0.7) {
          _rejected = true;
          return null;
        }
        final full = _minAngle <= exercise.depthAngle &&
            _minHip <= (exercise.depthHip ?? 180);
        full ? complete++ : incomplete++;
        return Rep(full, _minAngle, _trunk, _bottom - _start, duration,
            _valid / _frames,
            _minHip,
            _shoulders.isEmpty
                ? null
                : (_shoulders..sort())[(_shoulders.length - 1) * 4 ~/ 5]);
      }
    }
    return null;
  }
}
