import 'package:flutter_test/flutter_test.dart';
import 'package:zaya_ai_coach/app/zaya_app.dart';
import 'package:zaya_ai_coach/core/configuration/app_config.dart';

void main() {
  testWidgets('dashboard reports honest engine status', (tester) async {
    await tester.pumpWidget(const ZayaApp(config: AppConfig()));
    expect(find.text('ZAYA AI Coach'), findsOneWidget);
    expect(find.text('Not implemented'), findsOneWidget);
  });
}
