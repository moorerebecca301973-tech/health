class Reminder {
  final String id;
  final String title;
  final DateTime scheduledTime;
  final bool isRecurring;
  final bool isEnabled;
  final bool isCompletedToday;

  Reminder({
    required this.id,
    required this.title,
    required this.scheduledTime,
    this.isRecurring = false,
    this.isEnabled = true,
    this.isCompletedToday = false,
  });

  Reminder copyWith({
    String? id,
    String? title,
    DateTime? scheduledTime,
    bool? isRecurring,
    bool? isEnabled,
    bool? isCompletedToday,
  }) {
    return Reminder(
      id: id ?? this.id,
      title: title ?? this.title,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      isRecurring: isRecurring ?? this.isRecurring,
      isEnabled: isEnabled ?? this.isEnabled,
      isCompletedToday: isCompletedToday ?? this.isCompletedToday,
    );
  }

  factory Reminder.fromJson(Map<String, dynamic> json) => Reminder(
        id: json['id'],
        title: json['title'],
        scheduledTime: DateTime.parse(json['scheduledTime']),
        isRecurring: json['isRecurring'],
        isEnabled: json['isEnabled'],
        isCompletedToday: json['isCompletedToday'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'scheduledTime': scheduledTime.toIso8601String(),
        'isRecurring': isRecurring,
        'isEnabled': isEnabled,
        'isCompletedToday': isCompletedToday,
      };
}
