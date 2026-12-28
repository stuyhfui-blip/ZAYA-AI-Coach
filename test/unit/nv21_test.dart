import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zaya_ai_coach/engines/pose_engine/nv21.dart';

void main() {
  test('splitNv21 separates V and U', () {
    final planes =
        splitNv21(Uint8List.fromList([1, 2, 3, 4, 90, 80]), 2, 2);
    expect(planes.y, [1, 2, 3, 4]);
    expect(planes.u, [80]);
    expect(planes.v, [90]);
  });
}
