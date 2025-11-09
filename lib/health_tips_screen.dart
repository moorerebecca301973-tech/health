import 'package:flutter/material.dart';

import 'health_tip.dart';

class HealthTipsScreen extends StatelessWidget {
  const HealthTipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // In a real app, you would fetch tips based on the user's profile
    final tips = [
      HealthTip(
        id: '1',
        title: 'Eat a Balanced Diet',
        content: 'Incorporate a variety of fruits, vegetables, and whole grains into your meals.',
        conditionTag: 'Nutrition',
        source: 'CDC',
      ),
      HealthTip(
        id: '2',
        title: 'Stay Active',
        content: 'Aim for at least 30 minutes of moderate-intensity exercise most days of the week.',
        conditionTag: 'Fitness',
        source: 'WHO',
      ),
      HealthTip(
        id: '3',
        title: 'Get Enough Sleep',
        content: 'Aim for 7-9 hours of quality sleep per night.',
        conditionTag: 'Wellness',
        source: 'Sleep Foundation',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Health Tips')),
      body: ListView.builder(
        itemCount: tips.length,
        itemBuilder: (context, index) {
          final tip = tips[index];
          return Card(
            margin: const EdgeInsets.all(8.0),
            child: ListTile(
              title: Text(tip.title),
              subtitle: Text(tip.content),
              trailing: Text(tip.conditionTag),
            ),
          );
        },
      ),
    );
  }
}
