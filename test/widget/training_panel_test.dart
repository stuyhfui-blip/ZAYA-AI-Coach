import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zaya_ai_coach/features/coaching_lab/training_panel.dart';

void main() {
  testWidgets('shows the count and the correction', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: TrainingPanel(
          exercise: 'Push-up',
          count: 7,
          incomplete: 1,
          message: 'Go a little lower.',
          onChangeExercise: () {},
          onSwitchCamera: () {},
          onCopyReport: () {},
        ),
      ),
    ));
    expect(find.text('7'), findsOneWidget);
    expect(find.text('Go a little lower.'), findsOneWidget);
  });
}
