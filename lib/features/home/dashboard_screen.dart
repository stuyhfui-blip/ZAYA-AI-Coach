import 'package:material_ui/material_ui.dart';

import '../../core/configuration/app_config.dart';
import '../camera_lab/camera_lab_screen.dart';
import '../pose_lab/pose_lab_screen.dart';
import '../test_reports/reports_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({required this.config, super.key});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String)>[
      ('Project status', 'Exercise coaching'),
      ('Accuracy', 'Not measured yet'),
      ('Exercise recognition', 'Not implemented'),
    ];
    void open(Widget screen) => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    return Scaffold(
      appBar: AppBar(title: Text(config.appName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final (title, value) in rows)
            Card(child: ListTile(title: Text(title), subtitle: Text(value))),
          FilledButton(
            onPressed: () => open(const PoseLabScreen(training: true)),
            child: const Text('Start training'),
          ),
          OutlinedButton(
            onPressed: () => open(const ReportsScreen()),
            child: const Text('Test reports'),
          ),
          TextButton(
            onPressed: () => open(const PoseLabScreen()),
            child: const Text('Open Pose Lab'),
          ),
          TextButton(
            onPressed: () => open(const CameraLabScreen()),
            child: const Text('Open Camera Lab'),
          ),
        ],
      ),
    );
  }
}
