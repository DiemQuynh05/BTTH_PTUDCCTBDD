// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:simple_note_app/main.dart';
import 'package:simple_note_app/models/note_adapter.dart';
import 'package:simple_note_app/models/note.dart';

void main() {
  testWidgets('App loads and shows My Notes appbar', (
    WidgetTester tester,
  ) async {
    TestWidgetsFlutterBinding.ensureInitialized();

    final tempDir = await Directory.systemTemp.createTemp('hive_test_');
    Hive.init(tempDir.path);
    Hive.registerAdapter(NoteAdapter());
    final box = await Hive.openBox<Note>('notes_test');

    await tester.pumpWidget(SimpleNoteApp(box: box));
    await tester.pumpAndSettle();

    expect(
      find.text('Smart Note - [Nguyễn Thị Diễm Quỳnh] - [2351160544]'),
      findsOneWidget,
    );

    await box.clear();
    await box.close();
  });
}
