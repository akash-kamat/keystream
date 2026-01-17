import 'package:hive/hive.dart';

class BookmarkModel {
  final String id;
  final String sessionId;
  final int wordIndex;
  final String? label;
  final DateTime createdAt;

  BookmarkModel({
    required this.id,
    required this.sessionId,
    required this.wordIndex,
    this.label,
    required this.createdAt,
  });
}

class BookmarkModelAdapter extends TypeAdapter<BookmarkModel> {
  @override
  final int typeId = 3;

  @override
  BookmarkModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }
    return BookmarkModel(
      id: fields[0] as String,
      sessionId: fields[1] as String,
      wordIndex: fields[2] as int,
      label: fields[3] as String?,
      createdAt: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, BookmarkModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.sessionId)
      ..writeByte(2)
      ..write(obj.wordIndex)
      ..writeByte(3)
      ..write(obj.label)
      ..writeByte(4)
      ..write(obj.createdAt);
  }
}
