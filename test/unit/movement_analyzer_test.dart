import 'package:flutter_test/flutter_test.dart';
import 'package:zaya_ai_coach/engines/movement_engine/movement_analyzer.dart';

void main() {
  test('detects flexing, then extending, with the range', () {
    final analyzer = MovementAnalyzer();
    var ms = 0;
    void feed(double a) => analyzer.add(
        {'leftKnee': a, 'leftHip': a}, Duration(milliseconds: ms += 100));
    for (final a in [170.0, 150.0, 120.0, 90.0]) {
      feed(a);
    }
    expect(analyzer.phase, MovementPhase.flexing);
    feed(120);
    expect(analyzer.phase, MovementPhase.extending);
    expect(analyzer.last!.range, 80);
  });
}
