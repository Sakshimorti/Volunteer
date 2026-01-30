import 'package:flutter/material.dart';
import 'impact_service.dart';

class ImpactScreen extends StatefulWidget {
  final String userId;
  const ImpactScreen({Key? key, required this.userId}) : super(key: key);

  @override
  State<ImpactScreen> createState() => _ImpactScreenState();
}

class _ImpactScreenState extends State<ImpactScreen> {
  late Future<Map<String, dynamic>> _futureImpact;

  @override
  void initState() {
    super.initState();
    _futureImpact = ImpactService.fetchImpact(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Impact')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _futureImpact,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: {snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('No impact data found.'));
          }
          final impact = snapshot.data!;
          final totalCompleted = impact['total_completed'] ?? 0;
          final history = (impact['history'] as List?) ?? [];
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Tasks Completed: $totalCompleted'),
                const SizedBox(height: 8),
                // If you track hours, add here
                // Text('Total Volunteering Hours: ...'),
                const SizedBox(height: 16),
                const Text('Past Activities:'),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final task = history[index];
                      return ListTile(
                        title: Text(task['description'] ?? 'No description'),
                        subtitle: Text('Status: ${task['status']}'),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
