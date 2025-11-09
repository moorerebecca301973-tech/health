import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import 'health_reading.dart';

class HealthDataService {
  final List<HealthReading> _mockReadings = [];
  late SharedPreferences _prefs;
  static const String _offlineQueueKey = 'offline_queue';

  HealthDataService() {
    _initialize();
  }

  Future<void> _initialize() async {
    _prefs = await SharedPreferences.getInstance();
    _generateMockData();
  }

  void _generateMockData() {
    final now = DateTime.now();
    final random = Random();

    for (int i = 0; i < 30; i++) {
      _mockReadings.add(HealthReading(
        id: 'hr$i',
        metricName: 'Heart Rate',
        value: (60 + random.nextInt(40)).toDouble(),
        unit: 'bpm',
        timestamp: now.subtract(Duration(days: i)),
        status: 'Normal',
        isSynced: true,
      ));
      _mockReadings.add(HealthReading(
        id: 'bp$i',
        metricName: 'Blood Pressure',
        value: (110 + random.nextInt(20)).toDouble(),
        unit: 'mmHg',
        timestamp: now.subtract(Duration(days: i)),
        status: 'Normal',
        isSynced: true,
      ));
      _mockReadings.add(HealthReading(
        id: 'bs$i',
        metricName: 'Blood Sugar',
        value: (80 + random.nextInt(40)).toDouble(),
        unit: 'mg/dL',
        timestamp: now.subtract(Duration(days: i)),
        status: 'Normal',
        isSynced: true,
      ));
    }

    _mockReadings.add(HealthReading(
      id: 'bs-critical',
      metricName: 'Blood Sugar',
      value: 260,
      unit: 'mg/dL',
      timestamp: now.subtract(const Duration(hours: 1)),
      status: 'Critical',
      isSynced: true,
    ));
  }

  Future<List<HealthReading>> getDashboardMetrics() async {
    final latestReadings = <HealthReading>[];
    final metricNames = {'Heart Rate', 'Blood Pressure', 'Blood Sugar'};

    for (final metricName in metricNames) {
      final readings = _mockReadings.where((r) => r.metricName == metricName).toList();
      readings.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      if (readings.isNotEmpty) {
        latestReadings.add(readings.first);
      }
    }
    return latestReadings;
  }

  Future<List<HealthReading>> getWeeklyTrend(String metricName) async {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    return _mockReadings
        .where((r) => r.metricName == metricName && r.timestamp.isAfter(weekAgo))
        .toList();
  }

  Future<void> saveNewReading(HealthReading reading, bool isOnline) async {
    if (isOnline) {
      _mockReadings.add(reading.copyWith(isSynced: true));
    } else {
      final queue = await getOfflineQueue();
      queue.add(reading);
      await _prefs.setString(_offlineQueueKey, jsonEncode(queue.map((r) => r.toJson()).toList()));
    }
  }

  Future<List<HealthReading>> getOfflineQueue() async {
    final queueString = _prefs.getString(_offlineQueueKey);
    if (queueString == null) {
      return [];
    }
    final List<dynamic> queueJson = jsonDecode(queueString);
    return queueJson.map((json) => HealthReading.fromJson(json)).toList();
  }

  Future<void> processSyncQueue() async {
    final queue = await getOfflineQueue();
    for (final item in queue) {
      _mockReadings.add(item.copyWith(isSynced: true));
    }
    await _prefs.remove(_offlineQueueKey);
  }

  List<Map<String, dynamic>> getReadingInputs() {
    return [
      {
        'name': 'Blood Pressure',
        'fields': [
          {
            'name': 'Systolic',
            'unit': 'mmHg',
          },
          {
            'name': 'Diastolic',
            'unit': 'mmHg',
          }
        ]
      },
      {
        'name': 'Blood Sugar',
        'fields': [
          {
            'name': 'Value',
            'unit': 'mg/dL',
          }
        ],
        'context': ['Fasting', 'Post-meal', 'Before Bed']
      },
      {
        'name': 'Weight',
        'fields': [
          {
            'name': 'Value',
            'unit': 'kg',
          }
        ]
      }
    ];
  }
}
