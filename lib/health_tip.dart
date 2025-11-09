class HealthTip {
  final String id;
  final String title;
  final String content;
  final String conditionTag;
  final String source;

  HealthTip({
    required this.id,
    required this.title,
    required this.content,
    required this.conditionTag,
    required this.source,
  });

  factory HealthTip.fromJson(Map<String, dynamic> json) => HealthTip(
        id: json['id'],
        title: json['title'],
        content: json['content'],
        conditionTag: json['conditionTag'],
        source: json['source'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'conditionTag': conditionTag,
        'source': source,
      };
}
