import 'package:flutter_test/flutter_test.dart';
import 'package:zaya_ai_coach/engines/analytics_engine/session_report.dart';
import 'package:zaya_ai_coach/engines/repetition_engine/rep_counter.dart';

void main() {
  test('lists totals and each rep', () {
    final text = sessionReport(
      provider: 'ML Kit',
      reps: const [
        Rep(true, 60, 30, Duration(seconds: 1), Duration(seconds: 2), 1),
      ],
      latencyMs: 90,
      processed: 10,
      dropped: 5,
    );
    expect(text, contains('1 complete, 0 incomplete'));
    expect(text, contains('1. complete | knee 60'));
  });
}
