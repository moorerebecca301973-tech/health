class HealthReading {
  final String id;
  final String metricName;
  final double value;
  final String unit;
  final DateTime timestamp;
  final String status;
  final bool isSynced;

  HealthReading({
    required this.id,
    required this.metricName,
    required this.value,
    required this.unit,
    required this.timestamp,
    required this.status,
    this.isSynced = false,
  });

  HealthReading copyWith({
    String? id,
    String? metricName,
    double? value,
    String? unit,
    DateTime? timestamp,
    String? status,
    bool? isSynced,
  }) {
    return HealthReading(
      id: id ?? this.id,
      metricName: metricName ?? this.metricName,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'metricName': metricName,
        'value': value,
        'unit': unit,
        'timestamp': timestamp.toIso8601String(),
        'status': status,
        'isSynced': isSynced,
      };

  factory HealthReading.fromJson(Map<String, dynamic> json) => HealthReading(
        id: json['id'],
        metricName: json['metricName'],
        value: json['value'],
        unit: json['unit'],
        timestamp: DateTime.parse(json['timestamp']),
        status: json['status'],
        isSynced: json['isSynced'],
      );
}
