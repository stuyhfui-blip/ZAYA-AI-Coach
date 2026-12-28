import 'dart:ui';

import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import 'pose_estimator.dart';

/// ML Kit adapter. Landmark ids are ML Kit's 33 enum names.
class MlKitPoseEstimator implements PoseEstimator {
  PoseDetector? _detector;

  @override
  Future<void> initialize() async {
    _detector = PoseDetector(
      options: PoseDetectorOptions(mode: PoseDetectionMode.stream),
    );
  }

  @override
  Future<List<Landmark>> estimatePose(PoseImage image) async {
    final detector = _detector;
    final rotation = InputImageRotationValue.fromRawValue(image.rotation);
    if (detector == null || rotation == null) return const [];
    final poses = await detector.processImage(
      InputImage.fromBytes(
        bytes: image.bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: rotation,
          format: InputImageFormat.nv21,
          bytesPerRow: image.bytesPerRow,
        ),
      ),
    );
    if (poses.isEmpty) return const [];
    return [
      for (final l in poses.first.landmarks.values)
        Landmark(l.type.name, l.x, l.y, l.z, l.likelihood, image.time),
    ];
  }

  @override
  Future<void> dispose() async {
    await _detector?.close();
    _detector = null;
  }
}
