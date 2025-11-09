import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'health_data_service.dart';
import 'health_reading.dart';

class MetricDetailScreen extends StatefulWidget {
  const MetricDetailScreen({super.key, required this.metricName});

  final String metricName;

  @override
  State<MetricDetailScreen> createState() => _MetricDetailScreenState();
}

class _MetricDetailScreenState extends State<MetricDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final healthDataService = Provider.of<HealthDataService>(context);

    return Scaffold(
      appBar: AppBar(title: Text(widget.metricName)),
      body: FutureBuilder<List<HealthReading>>(
        future: healthDataService.getWeeklyTrend(widget.metricName),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final readings = snapshot.data!;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                SizedBox(
                  height: 200,
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: readings
                              .map((r) => FlSpot(
                                  r.timestamp.millisecondsSinceEpoch
                                      .toDouble(),
                                  r.value))
                              .toList(),
                          isCurved: true,
                          color: Theme.of(context).primaryColor,
                          barWidth: 2,
                          isStrokeCapRound: true,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(show: false),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16.0),
                // Summary stats would go here
              ],
            ),
          );
        },
      ),
    );
  }
}
