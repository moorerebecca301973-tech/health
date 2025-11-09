import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'add_reminder_screen.dart';
import 'compliance_service.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminders'),
      ),
      body: Consumer<ComplianceService>(
        builder: (context, complianceService, child) {
          final reminders = complianceService.getReminders();
          if (reminders.isEmpty) {
            return const Center(
              child: Text('No reminders set. Tap + to add one!'),
            );
          }
          return ListView.builder(
            itemCount: reminders.length,
            itemBuilder: (context, index) {
              final reminder = reminders[index];
              return ListTile(
                title: Text(reminder.title),
                subtitle: Text(
                    '${reminder.scheduledTime.hour}:${reminder.scheduledTime.minute}'),
                trailing: Switch(
                  value: reminder.isEnabled,
                  onChanged: (value) {
                    // TODO: Implement toggle logic
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const AddReminderScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
