import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../config.dart';
import '../models/note.dart';
import 'add_edit_note_screen.dart';

class HomeScreen extends StatefulWidget {
  final Box<Note> box;
  const HomeScreen({super.key, required this.box});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final GoogleSignIn _googleSignIn = kIsWeb
      ? GoogleSignIn(clientId: OAuthConfig.webClientId)
      : GoogleSignIn();
  GoogleSignInAccount? _currentUser;
  List<Note> notes = [];
  List<Note> filtered = [];
  final searchController = TextEditingController();
  final List<Color> _pastelColors = const [
    Color(0xFFFFE5D9), // peach
    Color(0xFFDFF7E6), // mint
    Color(0xFFEDE7FF), // lavender
    Color(0xFFDFF4FF), // baby blue
    Color(0xFFFFF6D8), // pale yellow
    Color(0xFFFFE1F2), // pink
    Color(0xFFE6FFF2), // light green
  ];

  @override
  void initState() {
    super.initState();
    _reloadNotesFromBox();
    _googleSignIn.onCurrentUserChanged.listen((account) {
      setState(() => _currentUser = account);
    });
    _googleSignIn
        .signInSilently()
        .then((account) {
          setState(() => _currentUser = account);
        })
        .catchError((_) {});
  }

  String formatDate(DateTime date) {
    String day = date.day.toString().padLeft(2, '0');
    String month = date.month.toString().padLeft(2, '0');
    String year = date.year.toString();
    String hour = date.hour.toString().padLeft(2, '0');
    String minute = date.minute.toString().padLeft(2, '0');

    return "$day/$month/$year $hour:$minute";
  }

  Future<void> addOrUpdateNote(Note note, {int? index}) async {
    if (index == null) {
      await widget.box.add(note);
    } else {
      await widget.box.putAt(index, note);
    }
    await _reloadNotesFromBox();
    _applyFilter();
  }

  void deleteNote(int index) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Xóa ghi chú"),
        content: const Text("Bạn chắc chắn muốn xóa ghi chú này?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Hủy"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Xóa"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await widget.box.deleteAt(index);
      await _reloadNotesFromBox();
      _applyFilter();
    }
  }

  Future openAddScreen() async {
    final result = await Navigator.push(
      context,
      _createRoute(const AddEditNoteScreen()),
    );

    if (result != null) await addOrUpdateNote(result);
  }

  Future openEditScreen(Note note, int index) async {
    final result = await Navigator.push(
      context,
      _createRoute(AddEditNoteScreen(note: note)),
    );

    if (result != null) await addOrUpdateNote(result, index: index);
  }

  void _applyFilter() {
    final q = searchController.text.toLowerCase().trim();
    setState(() {
      filtered =
          notes.where((n) => !n.archived).where((n) {
            if (q.isEmpty) return true;
            final inTitle = n.title.toLowerCase().contains(q);
            final inContent = n.content.toLowerCase().contains(q);
            final inTags = n.tags.any((t) => t.toLowerCase().contains(q));
            return inTitle || inContent || inTags;
          }).toList()..sort((a, b) {
            if (a.pinned && !b.pinned) return -1;
            if (!a.pinned && b.pinned) return 1;
            return b.createdAt.compareTo(a.createdAt);
          });
    });
  }

  Future<void> _handleSignIn() async {
    try {
      await _googleSignIn.signIn();
    } catch (e) {
      debugPrint('Google sign in failed: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Đăng nhập thất bại')));
    }
  }

  Future<void> _handleSignOut() async {
    try {
      await _googleSignIn.disconnect();
      if (!mounted) return;
      setState(() => _currentUser = null);
    } catch (e) {
      debugPrint('Google sign out failed: $e');
    }
  }

  Future<void> _reloadNotesFromBox() async {
    notes = widget.box.values.cast<Note>().toList();
    setState(() {});
  }

  Route _createRoute(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final offset = Tween(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(animation);
        return SlideTransition(position: offset, child: child);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Smart Note - [Nguyễn Thị Diễm Quỳnh] - [2351160544]',
        ),
        actions: [
          if (_currentUser == null)
            TextButton.icon(
              onPressed: _handleSignIn,
              icon: const Icon(Icons.login, color: Colors.white),
              label: const Text(
                'Đăng nhập',
                style: TextStyle(color: Colors.white),
              ),
            )
          else
            PopupMenuButton<int>(
              tooltip: _currentUser?.displayName ?? 'Tài khoản',
              itemBuilder: (_) => [
                const PopupMenuItem(value: 1, child: Text('Đăng xuất')),
              ],
              onSelected: (v) {
                if (v == 1) _handleSignOut();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: CircleAvatar(
                  backgroundImage: _currentUser?.photoUrl != null
                      ? NetworkImage(_currentUser!.photoUrl!)
                      : null,
                  child: _currentUser?.photoUrl == null
                      ? Text((_currentUser?.displayName ?? 'U').substring(0, 1))
                      : null,
                ),
              ),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SizedBox(
              height: 40,
              child: TextField(
                controller: searchController,
                onChanged: (_) => _applyFilter(),
                decoration: InputDecoration(
                  hintText: 'Tìm kiếm tiêu đề, nội dung hoặc tag...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 4),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xffeef2ff), Color(0xfff8fafc)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: filtered.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.note_add,
                      size: 140,
                      color: Colors.grey.withAlpha((0.18 * 255).round()),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      "Bạn chưa có ghi chú nào, hãy tạo mới nhé!",
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  ],
                ),
              )
            : MasonryGridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                padding: const EdgeInsets.all(16),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final note = filtered[index];
                  final color =
                      _pastelColors[(note.title.hashCode & 0x7fffffff) %
                          _pastelColors.length];

                  return Dismissible(
                    key: ValueKey(
                      '${note.createdAt.millisecondsSinceEpoch}-${note.title.hashCode}',
                    ),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (direction) async {
                      final idx = notes.indexOf(note);
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Xác nhận'),
                          content: const Text(
                            'Bạn có chắc chắn muốn xóa ghi chú này không?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Hủy'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        await widget.box.deleteAt(idx);
                        await _reloadNotesFromBox();
                        _applyFilter();
                        return true;
                      }
                      return false;
                    },
                    background: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    child: GestureDetector(
                      onTap: () => openEditScreen(note, notes.indexOf(note)),
                      child: Card(
                        color: color,
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (note.pinned)
                                Align(
                                  alignment: Alignment.topRight,
                                  child: Icon(
                                    Icons.push_pin,
                                    color: Colors.orange,
                                    size: 18,
                                  ),
                                ),
                              Text(
                                note.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.black87,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                note.content,
                                style: const TextStyle(color: Colors.black54),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  ...note.tags.map(
                                    (t) => Chip(
                                      label: Text(t),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  ),
                                  ...note.attachments.map(
                                    (p) => GestureDetector(
                                      onTap: () => _openAttachment(p),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(6),
                                        child: Image.file(
                                          File(p),
                                          width: 40,
                                          height: 40,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.bottomRight,
                                child: Text(
                                  formatDate(note.createdAt),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: openAddScreen,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openAttachment(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg')) {
      showDialog(
        context: context,
        builder: (_) =>
            Dialog(child: InteractiveViewer(child: Image.file(File(path)))),
      );
    } else {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('File'),
          content: Text(path),
          actions: [
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: path));
                Navigator.pop(context);
              },
              child: const Text('Sao chép đường dẫn'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Đóng'),
            ),
          ],
        ),
      );
    }
  }
}
