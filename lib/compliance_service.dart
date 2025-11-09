import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'health_tip.dart';
import 'reminder.dart';

class ComplianceService extends ChangeNotifier {
  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  List<Reminder> _reminders = [];
  List<HealthTip> _healthTips = [];

  ComplianceService() {
    _initNotifications();
    _loadReminders();
    _loadHealthTips();
  }

  void _initNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );
    await _notifications.initialize(initializationSettings);
  }

  Future<void> _loadReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final remindersString = prefs.getString('reminders');
    if (remindersString != null) {
      final List<dynamic> reminderList = jsonDecode(remindersString);
      _reminders = reminderList.map((i) => Reminder.fromJson(i)).toList();
      notifyListeners();
    }
  }

  Future<void> _saveReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final remindersString = jsonEncode(_reminders.map((r) => r.toJson()).toList());
    await prefs.setString('reminders', remindersString);
  }

  List<Reminder> getReminders() => _reminders;

  Future<void> createReminder(Reminder reminder) async {
    _reminders.add(reminder);
    await _saveReminders();
    await _scheduleNotification(reminder);
    notifyListeners();
  }

  Future<void> deleteReminder(String id) async {
    _reminders.removeWhere((r) => r.id == id);
    await _saveReminders();
    await _notifications.cancel(id.hashCode);
    notifyListeners();
  }

  Future<void> _scheduleNotification(Reminder reminder) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'your channel id',
      'your channel name',
      channelDescription: 'your channel description',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: false,
    );
    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );
    await _notifications.show(
      reminder.id.hashCode,
      reminder.title,
      'Time to take your medication!',
      platformChannelSpecifics,
    );
  }

  void _loadHealthTips() {
    _healthTips = [
      HealthTip(
        id: 'ht1',
        title: 'Lower Your Sodium Intake',
        content:
            'High sodium consumption is a major risk factor for high blood pressure. The American Heart Association recommends no more than 2,300 milligrams (mg) a day and an ideal limit of no more than 1,500 mg per day for most adults.',
        conditionTag: 'Hypertension',
        source: 'American Heart Association',
      ),
      HealthTip(
        id: 'ht2',
        title: 'Monitor Your Blood Sugar Regularly',
        content:
            'Regular blood sugar monitoring is the most important thing you can do to manage type 1 or type 2 diabetes. You’ll be able to see what makes your numbers go up or down, such as eating different foods, taking your medicine, or being physically active.',
        conditionTag: 'Diabetes',
        source: 'CDC',
      ),
      HealthTip(
        id: 'ht3',
        title: 'The Importance of a Balanced Diet',
        content:
            'A balanced diet is one that gives your body the nutrients it needs to function correctly. To get the proper nutrition from your diet, you should consume the majority of your daily calories in fresh fruits, fresh vegetables, whole grains, legumes, nuts, and lean proteins.',
        conditionTag: 'General',
        source: 'WHO',
      ),
    ];
  }

  List<HealthTip> getPersonalizedTips(List<String> conditions) {
    if (conditions.isEmpty) {
      return _healthTips.where((tip) => tip.conditionTag == 'General').toList();
    }
    return _healthTips
        .where((tip) => conditions.contains(tip.conditionTag) || tip.conditionTag == 'General')
        .toList();
  }
}
