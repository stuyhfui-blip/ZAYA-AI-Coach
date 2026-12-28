import '../body_tracking/body_tracker.dart';
import '../form_analysis/form_analyzer.dart';
import '../repetition_engine/rep_counter.dart';

/// Camera problems come before technique.
String? cameraWarning(Map<String, double> angles, BodyOrientation view,
    String joint) {
  final seen =
      angles.containsKey('left$joint') || angles.containsKey('right$joint');
  if (!seen) return 'Your body is not fully visible. Move the phone back.';
  if (view == BodyOrientation.frontOrBack) return 'Turn sideways to the camera.';
  return null;
}

String repFeedback(Rep rep, List<FormIssue> issues) {
  if (rep.confidence < minRepConfidence) {
    return 'This rep could not be evaluated reliably.';
  }
  if (issues.isEmpty) return 'Good rep.';
  final first = issues.first;
  return '${first.feedback} (${first.measurement})';
}
