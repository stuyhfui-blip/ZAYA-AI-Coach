import 'package:flutter_test/flutter_test.dart';
import 'package:zaya_ai_coach/engines/camera_engine/frame_stats.dart';

void main() {
  test('fps counts only frames from the last second', () {
    final stats = FrameStats()
      ..add(Duration.zero)
      ..add(const Duration(milliseconds: 500))
      ..add(const Duration(milliseconds: 1200));
    expect(stats.fps, 2);
    expect(stats.total, 3);
  });
}
