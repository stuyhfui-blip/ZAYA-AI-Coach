import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:zaya_ai_coach/engines/pose_engine/pose_estimator.dart';

void main() {
  test('toView scales and mirrors', () {
    final p = toView(10, 20,
        image: const Point(100, 200),
        view: const Point(200, 400),
        mirror: true);
    expect(p, const Point<double>(180, 40));
  });
}
