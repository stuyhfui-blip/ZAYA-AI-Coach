import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zaya_ai_coach/engines/camera_engine/low_light.dart';

void main() {
  test('meanLuma ignores row padding', () {
    final plane = Uint8List.fromList([10, 20, 255, 30, 40, 255]);
    final luma =
        meanLuma(plane, width: 2, height: 2, bytesPerRow: 3, step: 1);
    expect(luma, 25);
  });
}
