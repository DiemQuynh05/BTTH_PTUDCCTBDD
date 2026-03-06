import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
// removed google_fonts override

import 'screens/home_screen.dart';
import 'models/note_adapter.dart';
import 'models/note.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase initialization failed: $e');
    debugPrint(
      'If you use FlutterFire, run `flutterfire configure` to generate firebase_options.dart or provide options to initializeApp().',
    );
  }

  await Hive.initFlutter();

  // Đăng ký adapter
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(NoteAdapter());
  }

  final box = await Hive.openBox<Note>('notes');
  runApp(SimpleNoteApp(box: box));
}

class SimpleNoteApp extends StatelessWidget {
  final Box<Note> box;
  const SimpleNoteApp({super.key, required this.box});

  // 1. Tách riêng phần Theme ra thành một hàm (Getter)
  ThemeData _buildTheme() {
    final baseTheme = ThemeData(
      useMaterial3: true,
      colorSchemeSeed: Colors.deepPurple,
    );

    return baseTheme.copyWith(
      scaffoldBackgroundColor: const Color(0xfff6f7fb),
      appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
      // Default font settings (removed custom font override)
    );
  }

  @override
  Widget build(BuildContext context) {
    // 2. MaterialApp bây giờ nhìn rất gọn gàng
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Simple Note App',
      theme: _buildTheme(), // Gọi hàm đã tách ở trên
      home: HomeScreen(box: box),
    );
  }
}
