
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import 'auth_service.dart';
import 'health_data_service.dart';
import 'health_reading.dart';
import 'login_screen.dart';
import 'main.dart';
import 'metric_detail_screen.dart';
import 'log_reading_screen.dart';
import 'offline_queue_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final healthDataService = Provider.of<HealthDataService>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: Icon(themeProvider.themeMode == ThemeMode.dark
                ? Icons.light_mode
                : Icons.dark_mode),
            onPressed: () => themeProvider.toggleTheme(),
            tooltip: 'Toggle Theme',
          ),
          IconButton(
            icon: const Icon(Icons.cloud_off),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (context) => const OfflineQueueScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final navigator = Navigator.of(context);
              await authService.logout();
              if (!mounted) return;
              navigator.pushReplacement(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<HealthReading>>(
        future: healthDataService.getDashboardMetrics(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final readings = snapshot.data!;
          final criticalReading = readings.firstWhere(
            (r) => r.status == 'Critical',
            orElse: () => HealthReading(
              id: '',
              metricName: '',
              value: 0,
              unit: '',
              timestamp: DateTime.now(),
              status: 'Normal',
            ),
          );

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              if (criticalReading.id.isNotEmpty)
                _buildCriticalAlert(context, criticalReading),
              const SizedBox(height: 16.0),
              _buildKeyIndicatorCards(context, readings),
              const SizedBox(height: 16.0),
              _buildHealthTips(),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const LogReadingScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCriticalAlert(BuildContext context, HealthReading reading) {
    return Card(
      color: Colors.red,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const Icon(Icons.warning, color: Colors.white),
            const SizedBox(width: 16.0),
            Expanded(
              child: Text(
                'CRITICAL: High ${reading.metricName} Detected.',
                style: const TextStyle(color: Colors.white),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () {
                // Dismiss the alert
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeyIndicatorCards(
      BuildContext context, List<HealthReading> readings) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16.0,
      crossAxisSpacing: 16.0,
      children: readings.map((reading) {
        return InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) =>
                    MetricDetailScreen(metricName: reading.metricName),
              ),
            );
          },
          child: _buildIndicatorCard(context, reading),
        );
      }).toList(),
    );
  }

  Widget _buildIndicatorCard(BuildContext context, HealthReading reading) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _getMetricIcon(reading.metricName),
                Text(
                  reading.status,
                  style: TextStyle(
                    color: _getStatusColor(reading.status),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            Text(
              reading.metricName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8.0),
            Text(
              '${reading.value.toStringAsFixed(1)} ${reading.unit}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8.0),
            Expanded(
              child: FutureBuilder<List<HealthReading>>(
                future: Provider.of<HealthDataService>(context)
                    .getWeeklyTrend(reading.metricName),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const SizedBox();
                  }
                  final trendData = snapshot.data!;
                  return LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: trendData
                              .map((r) => FlSpot(
                                  r.timestamp.millisecondsSinceEpoch
                                      .toDouble(),
                                  r.value))
                              .toList(),
                          isCurved: true,
                          color: _getStatusColor(reading.status),
                          barWidth: 2,
                          isStrokeCapRound: true,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(show: false),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthTips() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Health Tips',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8.0),
        SizedBox(
          height: 120,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildTipCard(
                'Reduce Sodium Intake',
                'For a healthier heart, try to limit your sodium intake.',
                Colors.blue,
              ),
              _buildTipCard(
                'Stay Hydrated',
                'Drink plenty of water throughout the day.',
                Colors.green,
              ),
              _buildTipCard(
                'Get Moving',
                'Aim for at least 30 minutes of moderate exercise each day.',
                Colors.orange,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTipCard(String title, String subtitle, Color color) {
    return Card(
      color: color,
      child: SizedBox(
        width: 200,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8.0),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Icon _getMetricIcon(String metricName) {
    switch (metricName) {
      case 'Heart Rate':
        return const Icon(FontAwesomeIcons.heartPulse);
      case 'Blood Pressure':
        return const Icon(FontAwesomeIcons.stethoscope);
      case 'Blood Sugar':
        return const Icon(FontAwesomeIcons.syringe);
      default:
        return const Icon(FontAwesomeIcons.question);
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Normal':
        return Colors.green;
      case 'Caution':
        return Colors.orange;
      case 'Critical':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
