import 'dart:math';

import '../pose_engine/pose_estimator.dart';

/// Front and back views cannot be told apart from 2D widths alone.
enum BodyOrientation { frontOrBack, angled, side, unknown }

class TrackedBody {
  const TrackedBody(this.landmarks, this.stability, this.orientation);

  final List<Landmark> landmarks;

  /// 0-1: smoothed share of core joints that are confident and not jumping.
  final double stability;
  final BodyOrientation orientation;
}

/// Simplified One Euro filtering with jump rejection. Unseen joints are never invented.
class BodyTracker {
  static const double minConfidence = 0.65;
  static const double minCutoff = 1.5; // Hz when still.
  static const double beta = 5; // Raises the cutoff as movement speeds up.
  static const double maxJump = 0.25; // Share of image height per frame.
  static const Duration maxGap = Duration(milliseconds: 500);
  static final List<String> core = [
    for (final side in ['left', 'right'])
      for (final joint in [
        'Shoulder',
        'Elbow',
        'Wrist',
        'Hip',
        'Knee',
        'Ankle'
      ])
        '$side$joint',
  ];

  final Map<String, _State> _states = {};
  double _stability = 0;

  void reset() {
    _states.clear();
    _stability = 0;
  }

  TrackedBody update(List<Landmark> raw, double imageHeight,
      [double? imageWidth]) {
    final out = <String, Landmark>{};
    final jumped = <String>{};
    for (final l in raw) {
      if ((l.visibility ?? l.presence) < minConfidence) continue;
      // Points outside the frame are guesses, not observations.
      if (imageWidth != null &&
          (l.x < 0 || l.x > imageWidth || l.y < 0 || l.y > imageHeight)) {
        continue;
      }
      final old = _states[l.id];
      var x = l.x;
      var y = l.y;
      if (old != null && l.time > old.time && l.time - old.time <= maxGap) {
        final dt = (l.time - old.time).inMicroseconds / 1e6;
        final dist = Point(x - old.x, y - old.y).magnitude / imageHeight;
        if (dist > maxJump && !old.rejected) {
          // Skip one outlier. If it persists, it is accepted next frame.
          old.rejected = true;
          jumped.add(l.id);
          continue;
        }
        if (!old.rejected) {
          final cutoff = minCutoff + beta * dist / dt;
          final a = 1 / (1 + 1 / (2 * pi * cutoff * dt));
          x = old.x + a * (x - old.x);
          y = old.y + a * (y - old.y);
        }
      }
      _states[l.id] = _State(x, y, l.time);
      out[l.id] =
          Landmark(l.id, x, y, l.z, l.presence, l.time, l.visibility);
    }
    final good =
        core.where((id) => out.containsKey(id) && !jumped.contains(id)).length;
    _stability = 0.8 * _stability + 0.2 * good / core.length;
    return TrackedBody(out.values.toList(), _stability, _orientation(out));
  }

  /// Provisional thresholds on shoulder width relative to torso length.
  BodyOrientation _orientation(Map<String, Landmark> p) {
    final ls = p['leftShoulder'];
    final rs = p['rightShoulder'];
    final lh = p['leftHip'];
    final rh = p['rightHip'];
    if (ls == null || rs == null || lh == null || rh == null) {
      return BodyOrientation.unknown;
    }
    final torso = Point((ls.x + rs.x - lh.x - rh.x) / 2,
            (ls.y + rs.y - lh.y - rh.y) / 2)
        .magnitude;
    if (torso == 0) return BodyOrientation.unknown;
    final ratio = Point(ls.x - rs.x, ls.y - rs.y).magnitude / torso;
    if (ratio > 0.55) return BodyOrientation.frontOrBack;
    return ratio < 0.3 ? BodyOrientation.side : BodyOrientation.angled;
  }
}

class _State {
  _State(this.x, this.y, this.time);

  final double x;
  final double y;
  final Duration time;
  bool rejected = false;
}
