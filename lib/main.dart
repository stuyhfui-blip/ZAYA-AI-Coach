import 'package:material_ui/material_ui.dart';

import 'app/zaya_app.dart';
import 'core/configuration/app_config.dart';
import 'core/logging/app_logger.dart';

void main() {
  const AppLogger logger = DeveloperLogger();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    logger.error('Flutter error', details.exception, details.stack);
  };
  runApp(const ZayaApp(config: AppConfig()));
}
