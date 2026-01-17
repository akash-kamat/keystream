/// Simple session model - just stores the text to read
class SessionModel {
  final String id;
  final String title;
  final String originalText;
  final DateTime createdAt;
  final DateTime? lastPlayedAt;

  SessionModel({
    required this.id,
    required this.title,
    required this.originalText,
    required this.createdAt,
    this.lastPlayedAt,
  });

  SessionModel copyWith({
    String? id,
    String? title,
    String? originalText,
    DateTime? createdAt,
    DateTime? lastPlayedAt,
  }) {
    return SessionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      originalText: originalText ?? this.originalText,
      createdAt: createdAt ?? this.createdAt,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'originalText': originalText,
    'createdAt': createdAt.toIso8601String(),
    'lastPlayedAt': lastPlayedAt?.toIso8601String(),
  };

  factory SessionModel.fromJson(Map<String, dynamic> json) => SessionModel(
    id: json['id'] as String,
    title: json['title'] as String,
    originalText: json['originalText'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    lastPlayedAt: json['lastPlayedAt'] != null
        ? DateTime.parse(json['lastPlayedAt'] as String)
        : null,
  );
}
