import '../exercise_engine/exercise_definition.dart';
import '../repetition_engine/rep_counter.dart';

/// A measured fact plus its coaching text.
class FormIssue {
  const FormIssue(this.id, this.region, this.measurement, this.feedback);

  final String id;
  final String region;
  final String measurement;
  final String feedback;
}

const double minRepConfidence = 0.7;

/// Ordered by priority. Empty when the evidence is too weak to judge.
List<FormIssue> analyzeRep(Rep rep, ExerciseDefinition exercise) {
  if (rep.confidence < minRepConfidence) return const [];
  final trunk = rep.maxTrunk;
  final maxTrunk = exercise.maxTrunk;
  final minHip = exercise.minHip;
  return [
    if (!rep.complete)
      FormIssue('shallow_depth', exercise.joint,
          'min ${exercise.joint} ${rep.minAngle.round()}°', 'Go a little lower.'),
    if (minHip != null && rep.minHip < minHip)
      FormIssue('body_line', 'hips', 'min hip ${rep.minHip.round()}°',
          'Keep your body in a straight line.'),
    if (trunk != null && maxTrunk != null && trunk > maxTrunk)
      FormIssue('trunk_lean', 'trunk', 'max lean ${trunk.round()}°',
          'Keep your chest more upright.'),
    if (rep.descent < const Duration(milliseconds: 600))
      FormIssue('fast_descent', 'whole body',
          '${rep.descent.inMilliseconds} ms down', 'Control the way down.'),
  ];
}
