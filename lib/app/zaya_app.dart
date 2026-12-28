import 'package:material_ui/material_ui.dart';

import '../core/configuration/app_config.dart';
import '../features/home/dashboard_screen.dart';
import 'app_theme.dart';

class ZayaApp extends StatelessWidget {
  const ZayaApp({required this.config, super.key});

  final AppConfig config;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: config.appName,
        theme: buildDarkTheme(),
        home: DashboardScreen(config: config),
      );
}
