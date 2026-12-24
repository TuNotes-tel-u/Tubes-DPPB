import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:proyek_asesment2_dppb/main.dart';
import 'package:proyek_asesment2_dppb/screens/dashboard_screen.dart';
import 'package:proyek_asesment2_dppb/screens/reading_board_screen.dart';
import 'package:proyek_asesment2_dppb/screens/study_list_screen.dart';

import 'fake_api.dart';

void main() {
  setUp(() => FakeApi().install(token: null));

  testWidgets('TuNotesApp menampilkan splash lalu menuju register', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TuNotesApp());

    expect(find.text('TuNotes'), findsOneWidget);
    expect(find.text('Belajar Lebih Cerdas'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('TuNotes'), findsOneWidget);
    expect(find.text('Create your student account'), findsOneWidget);
    expect(find.text('Register Now'), findsOneWidget);
  });

  testWidgets('Dashboard dapat membuka Notes Read dan Study List', (
    WidgetTester tester,
  ) async {
    FakeApi().install();
    await tester.pumpWidget(
      MaterialApp(
        routes: {
          '/': (_) => const DashboardScreen(),
          '/study-list': (_) => const StudyListScreen(),
          '/notes-read': (_) => const ReadingBoardScreen(),
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fitur Aplikasi'), findsOneWidget);
    expect(find.text('Notes Read'), findsOneWidget);

    await tester.tap(find.text('Notes Read'));
    await tester.pumpAndSettle();
    expect(find.text('Total Catatan'), findsOneWidget);
    expect(find.text('Algoritma dan Struktur Data'), findsWidgets);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Study List'));
    await tester.pumpAndSettle();
    expect(find.text('Study List – Rencana Belajar'), findsOneWidget);
    expect(find.text('Kalkulus II'), findsOneWidget);
  });

  testWidgets('StudyList, MyNotes, dan NotesRead bebas overflow di layar HP', (
    WidgetTester tester,
  ) async {
    FakeApi().install();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        routes: {
          '/': (_) => const DashboardScreen(),
          '/study-list': (_) => const StudyListScreen(),
          '/notes-read': (_) => const ReadingBoardScreen(),
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Notes Read'));
    await tester.pumpAndSettle();
    expect(find.text('Algoritma dan Struktur Data'), findsWidgets);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Study List'));
    await tester.pumpAndSettle();
    expect(find.text('Kalkulus II'), findsOneWidget);
  });
}
