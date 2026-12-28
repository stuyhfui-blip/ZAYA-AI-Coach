import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart'
    show PoseLandmarkType;
import 'package:kwon_mediapipe_landmarker/kwon_mediapipe_landmarker.dart' as mp;

import 'nv21.dart';
import 'pose_estimator.dart';

/// MediaPipe lite model on CPU. Its 33 indices follow the same order as
/// ML Kit's PoseLandmarkType, so those names are reused as ids.
class MediaPipePoseEstimator implements PoseEstimator {
  @override
  Future<void> initialize() =>
      mp.KwonMediapipeLandmarker.initialize(face: false, pose: true);

  @override
  Future<List<Landmark>> estimatePose(PoseImage image) async {
    final planes = splitNv21(image.bytes, image.width, image.height);
    final result = await mp.KwonMediapipeLandmarker.detectFromCamera(
      planes: [planes.y, planes.u, planes.v],
      width: image.width,
      height: image.height,
      rotation: image.rotation,
      format: 'yuv420',
      // The plugin halves the chroma stride itself.
      bytesPerRow: [image.width, image.width, image.width],
    );
    final turned = image.rotation == 90 || image.rotation == 270;
    final w = turned ? image.height : image.width;
    final h = turned ? image.width : image.height;
    return [
      for (final l in result.pose?.landmarks ?? const <mp.Landmark>[])
        Landmark(PoseLandmarkType.values[l.index].name, l.x * w, l.y * h,
            l.z * w, l.presence ?? 0, image.time, l.visibility),
    ];
  }

  @override
  Future<void> dispose() async {
    if (mp.KwonMediapipeLandmarker.isInitialized) {
      await mp.KwonMediapipeLandmarker.dispose();
    }
  }
}
