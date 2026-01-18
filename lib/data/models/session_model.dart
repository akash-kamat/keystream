import 'package:hive/hive.dart';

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
  final List<String> tags;
  final String? folder;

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
    this.tags = const [],
    this.folder,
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
    List<String>? tags,
    String? folder,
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
      tags: tags ?? this.tags,
      folder: folder ?? this.folder,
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
    'tags': tags,
    'folder': folder,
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
    tags:
        (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
        const [],
    folder: json['folder'] as String?,
  );
}

class SessionModelAdapter extends TypeAdapter<SessionModel> {
  @override
  final int typeId = 1;

  @override
  SessionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return SessionModel(
      id: fields[0] as String,
      title: fields[1] as String,
      originalText: fields[2] as String,
      createdAt: fields[3] as DateTime,
      lastPlayedAt: fields[4] as DateTime?,
      status: ProcessingStatus.values[fields[5] as int],
      progress: fields[6] as double,
      errorMessage: fields[7] as String?,
      hapticsStrength: fields[8] as String? ?? 'subtle',
      tags: (fields[9] as List?)?.cast<String>() ?? const [],
      folder: fields[10] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, SessionModel obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.originalText)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.lastPlayedAt)
      ..writeByte(5)
      ..write(obj.status.index)
      ..writeByte(6)
      ..write(obj.progress)
      ..writeByte(7)
      ..write(obj.errorMessage)
      ..writeByte(8)
      ..write(obj.hapticsStrength)
      ..writeByte(9)
      ..write(obj.tags)
      ..writeByte(10)
      ..write(obj.folder);
  }
}
