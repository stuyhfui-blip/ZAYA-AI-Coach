import 'package:material_ui/material_ui.dart';

/// Large, readable-from-a-distance view of a training session.
class TrainingPanel extends StatelessWidget {
  const TrainingPanel({
    required this.exercise,
    required this.count,
    required this.incomplete,
    required this.message,
    required this.onChangeExercise,
    required this.onSwitchCamera,
    required this.onCopyReport,
    super.key,
  });

  final String exercise;
  final int count;
  final int incomplete;
  final String message;
  /// Null hides the button, when a host app has chosen the exercise.
  final VoidCallback? onChangeExercise;
  final VoidCallback onSwitchCamera;
  final VoidCallback onCopyReport;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        children: [
          Text('$count', style: text.displayLarge?.copyWith(fontSize: 112)),
          Text('Incomplete: $incomplete', style: text.titleMedium),
          const SizedBox(height: 8),
          Text(message,
              textAlign: TextAlign.center, style: text.headlineSmall),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              if (onChangeExercise != null)
                FilledButton(
                    onPressed: onChangeExercise, child: Text(exercise)),
              OutlinedButton(
                  onPressed: onSwitchCamera,
                  child: const Text('Switch camera')),
              TextButton(
                  onPressed: onCopyReport, child: const Text('Copy report')),
            ],
          ),
        ],
      ),
    );
  }
}
