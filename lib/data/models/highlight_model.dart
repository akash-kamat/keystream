import 'package:hive/hive.dart';

class HighlightModel {
  final String id;
  final String sessionId;
  final int startIndex;
  final int endIndex;
  final int color;
  final DateTime createdAt;

  HighlightModel({
    required this.id,
    required this.sessionId,
    required this.startIndex,
    required this.endIndex,
    required this.color,
    required this.createdAt,
  });
}

class HighlightModelAdapter extends TypeAdapter<HighlightModel> {
  @override
  final int typeId = 2;

  @override
  HighlightModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return HighlightModel(
      id: fields[0] as String,
      sessionId: fields[1] as String,
      startIndex: fields[2] as int,
      endIndex: fields[3] as int,
      color: fields[4] as int,
      createdAt: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, HighlightModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.sessionId)
      ..writeByte(2)
      ..write(obj.startIndex)
      ..writeByte(3)
      ..write(obj.endIndex)
      ..writeByte(4)
      ..write(obj.color)
      ..writeByte(5)
      ..write(obj.createdAt);
  }
}
