/// Thresholds are provisional until validated against annotated videos.
class ExerciseDefinition {
  const ExerciseDefinition({
    required this.id,
    required this.name,
    required this.muscles,
    required this.standingKnee,
    required this.startKnee,
    required this.partialKnee,
    required this.depthKnee,
    required this.depthHip,
    required this.maxTrunk,
    required this.limitations,
  });

  final String id;
  final String name;
  final String muscles;
  final double standingKnee;
  final double startKnee;
  final double partialKnee;
  final double depthKnee;
  final double depthHip;
  final double maxTrunk;
  final String limitations;
}

const squat = ExerciseDefinition(
  id: 'bodyweight_squat',
  name: 'Bodyweight squat',
  muscles: 'Quadriceps, glutes; secondary: hamstrings, core',
  standingKnee: 160,
  startKnee: 145,
  partialKnee: 130,
  depthKnee: 100,
  depthHip: 115,
  maxTrunk: 55,
  limitations: 'Side view only. 2D angles; knee valgus is not visible.',
);
