import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/local_storage/session_store.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Test Reports')),
        body: FutureBuilder<List<String>>(
          future: SessionStore.all(),
          builder: (context, snapshot) {
            final sessions = snapshot.data;
            if (snapshot.hasError) {
              return const Center(child: Text('Could not read reports.'));
            }
            if (sessions == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (sessions.isEmpty) {
              return const Center(child: Text('No sessions yet.'));
            }
            return ListView(
              children: [
                for (final entry in sessions)
                  ExpansionTile(
                    title: Text(entry.split('\n').take(2).join('  ')),
                    childrenPadding: const EdgeInsets.all(12),
                    children: [
                      Text(entry),
                      TextButton(
                        onPressed: () =>
                            Clipboard.setData(ClipboardData(text: entry)),
                        child: const Text('Copy'),
                      ),
                    ],
                  ),
              ],
            );
          },
        ),
      );
}
