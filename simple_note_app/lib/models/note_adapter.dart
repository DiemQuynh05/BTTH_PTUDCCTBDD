import 'package:hive/hive.dart';
import 'note.dart';

class NoteAdapter extends TypeAdapter<Note> {
  @override
  final int typeId = 0;

  @override
  Note read(BinaryReader reader) {
    final title = reader.readString();
    final content = reader.readString();
    final createdAtMillis = reader.readInt();
    final tags = reader.readList().cast<String>();
    final folder = reader.readBool() ? reader.readString() : null;
    final pinned = reader.readBool();
    final archived = reader.readBool();
    final attachments = reader.readList().cast<String>();

    return Note(
      title: title,
      content: content,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMillis),
      tags: tags,
      folder: folder,
      pinned: pinned,
      archived: archived,
      attachments: attachments,
    );
  }

  @override
  void write(BinaryWriter writer, Note obj) {
    writer.writeString(obj.title);
    writer.writeString(obj.content);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeList(obj.tags);
    if (obj.folder != null) {
      writer.writeBool(true);
      writer.writeString(obj.folder!);
    } else {
      writer.writeBool(false);
    }
    writer.writeBool(obj.pinned);
    writer.writeBool(obj.archived);
    writer.writeList(obj.attachments);
  }
}
