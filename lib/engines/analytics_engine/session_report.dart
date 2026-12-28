import '../repetition_engine/rep_counter.dart';

/// Plain-text record of one squat session, for manual validation.
String sessionReport({
  required String provider,
  String exercise = 'Squat',
  String joint = 'knee',
  required List<Rep> reps,
  required int latencyMs,
  required int processed,
  required int dropped,
}) =>
    [
      'ZAYA ${exercise.toLowerCase()} session',
      'Provider: $provider',
      'Average latency: $latencyMs ms',
      'Frames processed/dropped: $processed/$dropped',
      'Reps: ${reps.where((r) => r.complete).length} complete, '
          '${reps.where((r) => !r.complete).length} incomplete',
      for (final (i, r) in reps.indexed)
        '${i + 1}. ${r.complete ? 'complete' : 'incomplete'} | '
            '$joint ${r.minAngle.round()} | trunk ${r.maxTrunk?.round() ?? '-'} | '
            'down ${r.descent.inMilliseconds} ms | '
            'total ${r.duration.inMilliseconds} ms | '
            'confidence ${r.confidence.toStringAsFixed(2)}',
    ].join('\n');
