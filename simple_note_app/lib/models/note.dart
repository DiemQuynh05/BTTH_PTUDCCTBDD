class Note {
  String title;
  String content;
  DateTime createdAt;
  List<String> tags;
  String? folder;
  bool pinned;
  bool archived;
  List<String> attachments;

  Note({
    required this.title,
    required this.content,
    required this.createdAt,
    this.tags = const [],
    this.folder,
    this.pinned = false,
    this.archived = false,
    this.attachments = const [],
  });
}
