import 'package:material_ui/material_ui.dart';

import '../../core/configuration/app_config.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({required this.config, super.key});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String)>[
      ('Project status', '${config.phase}: foundation'),
      ('Engines', 'Not implemented'),
      ('Device information', 'Not collected yet'),
      ('Processing', 'Idle'),
      ('Latest test results', 'None recorded'),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(config.appName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final (title, value) in rows)
            Card(child: ListTile(title: Text(title), subtitle: Text(value))),
        ],
      ),
    );
  }
}
