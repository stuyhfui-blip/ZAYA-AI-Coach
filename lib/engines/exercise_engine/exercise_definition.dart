/// Thresholds are provisional until validated against annotated videos.
class ExerciseDefinition {
  const ExerciseDefinition({
    required this.id,
    required this.name,
    required this.muscles,
    required this.joint,
    required this.topAngle,
    required this.startAngle,
    required this.partialAngle,
    required this.depthAngle,
    required this.limitations,
    this.depthHip,
    this.maxTrunk,
    this.minHip,
    this.abortHip,
  });

  final String id;
  final String name;
  final String muscles;

  /// The joint that drives the repetition, such as `Knee` or `Elbow`.
  final String joint;
  final double topAngle;
  final double startAngle;
  final double partialAngle;
  final double depthAngle;

  /// Hip must also fold to this angle for a full rep.
  final double? depthHip;
  final double? maxTrunk;

  /// Below this hip angle the body line is broken.
  final double? minHip;
  final String limitations;

  /// Below this hip angle the person has left the exercise position.
  final double? abortHip;
}

const squat = ExerciseDefinition(
  id: 'bodyweight_squat',
  name: 'Bodyweight squat',
  muscles: 'Quadriceps, glutes; secondary: hamstrings, core',
  joint: 'Knee',
  topAngle: 160,
  startAngle: 145,
  partialAngle: 130,
  depthAngle: 75,
  depthHip: 85,
  maxTrunk: 55,
  limitations: 'Side view only. 2D angles; knee valgus is not visible.',
);

const pushUp = ExerciseDefinition(
  id: 'push_up',
  name: 'Push-up',
  muscles: 'Chest, triceps; secondary: shoulders, core',
  joint: 'Elbow',
  topAngle: 140,
  startAngle: 125,
  partialAngle: 115,
  depthAngle: 90,
  minHip: 150,
  abortHip: 120,
  limitations: 'Side view only, knees visible. Elbow flare is not visible.',
);
