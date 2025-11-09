import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'health_data_service.dart';

class OfflineQueueScreen extends StatelessWidget {
  const OfflineQueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final healthDataService = Provider.of<HealthDataService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline Data Queue'),
      ),
      body: FutureBuilder(
        future: healthDataService.getOfflineQueue(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final queue = snapshot.data!;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  '${queue.length} items in queue',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: queue.length,
                  itemBuilder: (context, index) {
                    final reading = queue[index];
                    return ListTile(
                      title: Text(reading.metricName),
                      subtitle: Text(
                          '${reading.value} ${reading.unit} at ${reading.timestamp}'),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  onPressed: () {
                    healthDataService.processSyncQueue();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Synchronization Complete')),
                    );
                  },
                  child: const Text('Sync Data Now'),
                ),
              )
            ],
          );
        },
      ),
    );
  }
}
