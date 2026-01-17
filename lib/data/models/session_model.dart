/// Processing status for background jobs
enum ProcessingStatus { pending, processing, completed, failed }

/// Simple session model - just stores the text to read
class SessionModel {
  final String id;
  final String title;
  final String originalText;
  final DateTime createdAt;
  final DateTime? lastPlayedAt;
  final ProcessingStatus status;
  final double progress; // 0.0 to 1.0
  final String? errorMessage;
  final String hapticsStrength;

  SessionModel({
    required this.id,
    required this.title,
    required this.originalText,
    required this.createdAt,
    this.lastPlayedAt,
    this.status = ProcessingStatus.completed,
    this.progress = 1.0,
    this.errorMessage,
    this.hapticsStrength = 'subtle',
  });

  SessionModel copyWith({
    String? id,
    String? title,
    String? originalText,
    DateTime? createdAt,
    DateTime? lastPlayedAt,
    ProcessingStatus? status,
    double? progress,
    String? errorMessage,
    String? hapticsStrength,
  }) {
    return SessionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      originalText: originalText ?? this.originalText,
      createdAt: createdAt ?? this.createdAt,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      errorMessage: errorMessage ?? this.errorMessage,
      hapticsStrength: hapticsStrength ?? this.hapticsStrength,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'originalText': originalText,
    'createdAt': createdAt.toIso8601String(),
    'lastPlayedAt': lastPlayedAt?.toIso8601String(),
    'status': status.index,
    'progress': progress,
    'errorMessage': errorMessage,
    'hapticsStrength': hapticsStrength,
  };

  factory SessionModel.fromJson(Map<String, dynamic> json) => SessionModel(
    id: json['id'] as String,
    title: json['title'] as String,
    originalText: json['originalText'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    lastPlayedAt: json['lastPlayedAt'] != null
        ? DateTime.parse(json['lastPlayedAt'] as String)
        : null,
    status: json['status'] != null
        ? ProcessingStatus.values[json['status'] as int]
        : ProcessingStatus.completed,
    progress: (json['progress'] as num?)?.toDouble() ?? 1.0,
    errorMessage: json['errorMessage'] as String?,
    hapticsStrength: json['hapticsStrength'] as String? ?? 'subtle',
  );
}
