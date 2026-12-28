import 'package:material_ui/material_ui.dart';

ThemeData buildDarkTheme() => ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF00C2A8),
        brightness: Brightness.dark,
      ),
    );
