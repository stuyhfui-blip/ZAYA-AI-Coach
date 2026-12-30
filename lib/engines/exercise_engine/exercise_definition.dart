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
    this.needsHip = true,
    this.raises = false,
    this.frontView = false,
    this.maxShoulder,
    this.shallowId = 'shallow_depth',
    this.shallowText = 'Go a little lower.',
    this.fastId = 'fast_descent',
    this.fastText = 'Control the way down.',
    this.trunkId = 'trunk_lean',
    this.trunkText = 'Keep your chest more upright.',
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
  final bool needsHip;

  /// The joint angle grows during the rep. Thresholds then apply to
  /// 180 minus the angle.
  final bool raises;
  final bool frontView;

  /// Upper arm drift away from the trunk, in degrees.
  final double? maxShoulder;
  final String shallowId;
  final String shallowText;
  final String fastId;
  final String fastText;
  final String trunkId;
  final String trunkText;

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
  topAngle: 135,
  startAngle: 120,
  partialAngle: 115,
  depthAngle: 90,
  minHip: 150,
  abortHip: 120,
  limitations: 'Side view only, knees visible. Elbow flare is not visible.',
);

const bicepsCurl = ExerciseDefinition(
  id: 'biceps_curl',
  name: 'Biceps curl',
  muscles: 'Biceps; secondary: forearms',
  joint: 'Elbow',
  topAngle: 140,
  startAngle: 120,
  partialAngle: 100,
  depthAngle: 65,
  needsHip: false,
  maxShoulder: 40,
  maxTrunk: 20,
  shallowId: 'short_curl',
  shallowText: 'Curl higher.',
  fastId: 'fast_lift',
  fastText: 'Lift more slowly.',
  trunkId: 'trunk_swing',
  trunkText: 'Do not swing your back.',
  limitations: 'Experimental. Side view only; wrists are not judged.',
);

const lateralRaise = ExerciseDefinition(
  id: 'lateral_raise',
  name: 'Lateral raise',
  muscles: 'Side deltoids',
  joint: 'Shoulder',
  topAngle: 150,
  startAngle: 135,
  partialAngle: 125,
  depthAngle: 105,
  needsHip: false,
  raises: true,
  frontView: true,
  maxTrunk: 15,
  shallowId: 'low_raise',
  shallowText: 'Raise your arms higher.',
  fastId: 'fast_lift',
  fastText: 'Lift more slowly.',
  trunkId: 'trunk_swing',
  trunkText: 'Do not swing your body.',
  limitations: 'Experimental. Front view only; elbow bend is not judged.',
);

const List<ExerciseDefinition> exercises = [
  squat,
  pushUp,
  bicepsCurl,
  lateralRaise,
];

ExerciseDefinition nextExercise(ExerciseDefinition current) =>
    exercises[(exercises.indexOf(current) + 1) % exercises.length];
