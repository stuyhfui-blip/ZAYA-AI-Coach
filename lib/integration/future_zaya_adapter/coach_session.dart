import '../../engines/biomechanics/joint_angles.dart';
import '../../engines/body_tracking/body_tracker.dart';
import '../../engines/coaching_engine/coach.dart';
import '../../engines/coaching_engine/voice_phrases.dart';
import '../../engines/exercise_engine/exercise_definition.dart';
import '../../engines/form_analysis/form_analyzer.dart';
import '../../engines/pose_engine/pose_estimator.dart';
import '../../engines/repetition_engine/rep_counter.dart';

/// UI-free entry point to the coach: feed landmarks, read results.
class CoachSession {
  CoachSession(this.exercise) : reps = RepCounter(exercise);

  final ExerciseDefinition exercise;
  final RepCounter reps;
  final List<Rep> history = [];
  final BodyTracker _tracker = BodyTracker();
  TrackedBody? body;
  Map<String, double> angles = const {};
  late String _feedback = exercise.frontView
      ? 'Face the camera, upper body in view.'
      : 'Sideways to camera, full body in view.';

  String? _speech;

  /// The phrase to say for the latest event, returned once.
  String? takeSpeech() {
    final value = _speech;
    _speech = null;
    return value;
  }

  /// Camera problems are reported before technique.
  String get message =>
      cameraWarning(angles, body?.orientation ?? BodyOrientation.unknown,
          exercise.joint, frontView: exercise.frontView) ??
      _feedback;

  void update(List<Landmark> raw,
      {required double width,
      required double height,
      required Duration time}) {
    final tracked = body = _tracker.update(raw, height, width);
    angles = jointAngles(tracked.landmarks);
    // 2D angles are only usable from the view the exercise was defined for.
    final wrongView = tracked.orientation ==
        (exercise.frontView
            ? BodyOrientation.side
            : BodyOrientation.frontOrBack);
    final rep = reps.add(wrongView ? const {} : angles, time);
    if (reps.takeRejected()) {
      _feedback = 'Lost sight of you mid-rep. It was not counted.';
      _speech = lostPhrase;
    }
    if (rep != null) {
      history.add(rep);
      final issues = analyzeRep(rep, exercise);
      _speech = repPhrase(
          complete: rep.complete,
          count: reps.complete,
          issueId: issues.isEmpty ? null : issues.first.id);
      _feedback = '${repFeedback(rep, issues)}\n'
          'Last rep ${exercise.raises ? 'highest' : 'lowest'} '
          '${exercise.joint}: '
          '${(exercise.raises ? 180 - rep.minAngle : rep.minAngle).round()}°';
    }
  }
}
