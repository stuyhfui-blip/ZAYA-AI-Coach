import 'dart:math';
import 'dart:typed_data';

/// One body point in upright image pixels.
class Landmark {
  const Landmark(this.id, this.x, this.y, this.z, this.presence, this.time,
      [this.visibility]);

  final String id;
  final double x;
  final double y;
  final double z;

  /// ML Kit: in-frame likelihood (0-1). Not the same as MediaPipe visibility.
  final double presence;
  final Duration time;

  /// MediaPipe only.
  final double? visibility;
}

/// A camera frame in NV21 format.
class PoseImage {
  const PoseImage({
    required this.bytes,
    required this.width,
    required this.height,
    required this.bytesPerRow,
    required this.rotation,
    required this.time,
  });

  final Uint8List bytes;
  final int width;
  final int height;
  final int bytesPerRow;
  final int rotation;
  final Duration time;
}

/// Provider-independent contract. An empty list means no person was found.
abstract interface class PoseEstimator {
  Future<void> initialize();
  Future<List<Landmark>> estimatePose(PoseImage image);
  Future<void> dispose();
}

/// Maps an upright image point to view pixels, mirrored for front cameras.
Point<double> toView(
  double x,
  double y, {
  required Point<double> image,
  required Point<double> view,
  required bool mirror,
}) {
  final vx = x * view.x / image.x;
  return Point(mirror ? view.x - vx : vx, y * view.y / image.y);
}
