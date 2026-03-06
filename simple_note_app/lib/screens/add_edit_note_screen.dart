// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:convert';

import '../models/note.dart';
import 'handwriting_screen.dart';

class AddEditNoteScreen extends StatefulWidget {
  final Note? note;

  const AddEditNoteScreen({super.key, this.note});

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  final titleController = TextEditingController();
  final contentController = TextEditingController();
  final tagsController = TextEditingController();

  bool pinned = false;
  List<String> attachments = [];

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      titleController.text = widget.note!.title;
      contentController.text = widget.note!.content;
      tagsController.text = widget.note!.tags.join(', ');
      pinned = widget.note!.pinned;
      attachments = widget.note!.attachments.toList();
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    contentController.dispose();
    tagsController.dispose();
    super.dispose();
  }

  Future<void> _saveNoteJson(Note note) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/notes_autosave.json');

      List existing = [];
      if (await file.exists()) {
        try {
          final text = await file.readAsString();
          existing = jsonDecode(text) as List;
        } catch (_) {
          existing = [];
        }
      }

      final noteMap = {
        'title': note.title,
        'content': note.content,
        'createdAt': note.createdAt.toIso8601String(),
        'tags': note.tags,
        'pinned': note.pinned,
        'archived': note.archived,
        'attachments': note.attachments,
      };

      final idx = existing.indexWhere(
        (e) => e['createdAt'] == noteMap['createdAt'],
      );
      if (idx >= 0) {
        existing[idx] = noteMap;
      } else {
        existing.add(noteMap);
      }

      await file.writeAsString(jsonEncode(existing));
    } catch (_) {}
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    final appDir = await getApplicationDocumentsDirectory();
    final fileName =
        'img_${DateTime.now().millisecondsSinceEpoch}${_fileExtension(picked.path)}';
    final saved = await File(picked.path).copy('${appDir.path}/$fileName');
    setState(() => attachments.add(saved.path));
  }

  Future<void> _pickFile() async {
    final res = await FilePicker.platform.pickFiles(allowMultiple: false);
    if (res == null || res.files.isEmpty) return;
    final file = File(res.files.single.path!);
    final appDir = await getApplicationDocumentsDirectory();
    final fileName =
        'file_${DateTime.now().millisecondsSinceEpoch}_${res.files.single.name}';
    final saved = await file.copy('${appDir.path}/$fileName');
    setState(() => attachments.add(saved.path));
  }

  Future<void> _openHandwriting() async {
    final result = await Navigator.push<String?>(
      context,
      MaterialPageRoute(builder: (context) => const HandwritingScreen()),
    );
    if (result != null) setState(() => attachments.add(result));
  }

  String _fileExtension(String path) =>
      path.contains('.') ? path.substring(path.lastIndexOf('.')) : '';

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final note = Note(
          title: titleController.text,
          content: contentController.text,
          createdAt: widget.note?.createdAt ?? DateTime.now(),
          tags: tagsController.text
              .split(',')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList(),
          pinned: pinned,
          attachments: attachments,
        );

        final navigator = Navigator.of(context);
        await _saveNoteJson(note);
        navigator.pop(note);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.note == null ? 'Thêm ghi chú' : 'Sửa ghi chú'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'Tiêu đề',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: tagsController,
                decoration: InputDecoration(
                  labelText: 'Tags (phân tách bằng dấu ,)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                value: pinned,
                onChanged: (v) => setState(() => pinned = v),
                title: const Text('Ghim ghi chú'),
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TextField(
                  controller: contentController,
                  maxLines: null,
                  expands: true,
                  decoration: InputDecoration(
                    labelText: 'Nội dung',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (attachments.isNotEmpty) ...[
                SizedBox(
                  height: 80,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: attachments.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final p = attachments[i];
                      return Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child:
                                p.toLowerCase().endsWith('.png') ||
                                    p.toLowerCase().endsWith('.jpg') ||
                                    p.toLowerCase().endsWith('.jpeg')
                                ? Image.file(
                                    File(p),
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    width: 80,
                                    height: 80,
                                    color: Colors.grey[200],
                                    child: const Center(
                                      child: Icon(Icons.insert_drive_file),
                                    ),
                                  ),
                          ),
                          Positioned(
                            right: 0,
                            top: 0,
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => attachments.removeAt(i)),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.close,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.photo),
                      label: const Text('Thêm ảnh'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _pickFile,
                      icon: const Icon(Icons.attach_file),
                      label: const Text('Thêm file'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _openHandwriting,
                    icon: const Icon(Icons.brush),
                    label: const Text('Viết tay'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }
}
