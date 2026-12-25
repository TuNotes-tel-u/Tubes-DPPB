import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:proyek_asesment2_dppb/models/tunotes_models.dart';
import 'package:proyek_asesment2_dppb/screens/dashboard_screen.dart';
import 'package:proyek_asesment2_dppb/screens/detail_my_notes_screen.dart';
import 'package:proyek_asesment2_dppb/screens/entry_detail_screen.dart';
import 'package:proyek_asesment2_dppb/screens/entry_form_screen.dart';
import 'package:proyek_asesment2_dppb/screens/login_screen.dart';
import 'package:proyek_asesment2_dppb/screens/my_notes_screen.dart';
import 'package:proyek_asesment2_dppb/screens/notes_ai_screen.dart';
import 'package:proyek_asesment2_dppb/screens/reading_board_screen.dart';
import 'package:proyek_asesment2_dppb/screens/reading_detail_screen.dart';
import 'package:proyek_asesment2_dppb/screens/reading_form_screen.dart';
import 'package:proyek_asesment2_dppb/screens/reading_stats_screen.dart';
import 'package:proyek_asesment2_dppb/screens/register_screen.dart';
import 'package:proyek_asesment2_dppb/screens/splash_screen.dart';
import 'package:proyek_asesment2_dppb/screens/study_detail_screen.dart';
import 'package:proyek_asesment2_dppb/screens/study_form_screen.dart';
import 'package:proyek_asesment2_dppb/screens/study_list_screen.dart';
import 'package:proyek_asesment2_dppb/screens/update_notes_screen.dart';
import 'package:proyek_asesment2_dppb/screens/upload_notes_screen.dart';
import 'package:proyek_asesment2_dppb/theme/app_theme.dart';
import 'package:proyek_asesment2_dppb/utils/notes_repository.dart';
import 'package:proyek_asesment2_dppb/utils/reading_data.dart';

import 'fake_api.dart';

/// Ukuran landscape yang mewakili HP kecil, HP standar, dan tablet.
const Map<String, Size> _landscapeSizes = {
  'HP landscape 844x390': Size(844, 390),
  'HP kecil landscape 640x360': Size(640, 360),
  'tablet landscape 1280x800': Size(1280, 800),
};

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: TuNotesTheme.buildLightTheme(),
    home: child,
    routes: {
      '/splash': (_) => const SplashScreen(),
      '/register': (_) => const RegisterScreen(),
      '/login': (_) => const LoginScreen(),
      '/dashboard': (_) => const DashboardScreen(),
      '/my-notes': (_) => const MyNotesScreen(),
      '/study-list': (_) => const StudyListScreen(),
      '/notes-read': (_) => const ReadingBoardScreen(),
      '/reading-stats': (_) => const ReadingStatsScreen(),
      '/upload-notes': (_) => const UploadNotesScreen(),
    },
  );
}

Map<String, Widget> _screens() {
  const course = CourseItem(
    id: 1,
    semesterId: 1,
    name: 'Kalkulus II',
    code: 'MAT201',
    sks: 3,
  );
  final entry = CourseEntry(
    id: 1,
    title: 'Integral',
    date: DateTime(2026, 10, 15),
    isHomework: true,
  );
  return {
    'SplashScreen': const SplashScreen(),
    'RegisterScreen': const RegisterScreen(),
    'LoginScreen': const LoginScreen(),
    'DashboardScreen': const DashboardScreen(),
    'MyNotesScreen': const MyNotesScreen(),
    'DetailMyNotesScreen': DetailMyNotesScreen(
      categoryName: NotesRepository.categories.first.name,
    ),
    'UploadNotesScreen': const UploadNotesScreen(),
    'UpdateNotesScreen': UpdateNotesScreen(note: NotesRepository.notes.first),
    'StudyListScreen': const StudyListScreen(),
    'StudyDetailScreen': const StudyDetailScreen(initialCourse: course),
    'StudyFormScreen': const StudyFormScreen(
      args: CourseFormArgs(semesters: [Semester(id: 1, name: '2026 Ganjil')]),
    ),
    'EntryFormScreen': const EntryFormScreen(
      args: EntryFormArgs(courseId: 1, isHomework: false),
    ),
    'NotesAiScreen': const NotesAiScreen(),
    'EntryDetailScreen': EntryDetailScreen(
      args: EntryDetailArgs(course: course, entry: entry),
    ),
    'ReadingBoardScreen': const ReadingBoardScreen(),
    'ReadingDetailScreen': ReadingDetailScreen(reading: readingList.first),
    'ReadingFormScreen': const ReadingFormScreen(),
    'ReadingStatsScreen': const ReadingStatsScreen(),
  };
}

void _useLandscape(WidgetTester tester, [Size size = const Size(844, 390)]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  setUp(() => FakeApi().install());

  for (final sizeEntry in _landscapeSizes.entries) {
    group(sizeEntry.key, () {
      for (final screenEntry in _screens().entries) {
        testWidgets('${screenEntry.key} bebas overflow', (tester) async {
          tester.view.physicalSize = sizeEntry.value;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(_wrap(screenEntry.value));
          // Hindari pumpAndSettle agar tidak menunggu animasi/loading tak henti.
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 600));

          expect(tester.takeException(), isNull);
        });
      }
    });
  }

  group('HP landscape 844x390 – interaksi', () {
    testWidgets('bottom sheet notifikasi Dashboard bebas overflow', (
      tester,
    ) async {
      _useLandscape(tester);
      await tester.pumpWidget(_wrap(const DashboardScreen()));
      await tester.pump();

      await tester.tap(find.byIcon(Icons.notifications_none_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Notifikasi TuNotes'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('bottom sheet profil bebas overflow', (tester) async {
      _useLandscape(tester);
      await tester.pumpWidget(_wrap(const DashboardScreen()));
      await tester.pump();

      await tester.tap(find.text('Profile'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Keluar (Logout)'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('bottom sheet tambah semester bebas overflow', (tester) async {
      _useLandscape(tester);
      await tester.pumpWidget(_wrap(const StudyListScreen()));
      await tester.pump();

      final addSemesterButton = find.descendant(
        of: find.byType(FilledButton),
        matching: find.byIcon(Icons.add_rounded),
      );
      await tester.tap(addSemesterButton.first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Tambah Semester Baru'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('bottom sheet ubah progress bebas overflow', (tester) async {
      _useLandscape(tester);
      await tester.pumpWidget(_wrap(const ReadingBoardScreen()));
      await tester.pump();

      final progressButton = find.text('Ubah Progress').first;
      await tester.ensureVisible(progressButton);
      await tester.pump();
      await tester.tap(progressButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Ubah Progress Bacaan'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AlertDialog hapus bacaan bebas overflow', (tester) async {
      _useLandscape(tester);
      await tester.pumpWidget(_wrap(const ReadingBoardScreen()));
      await tester.pump();

      final moreButton = find.byIcon(Icons.more_horiz_rounded).first;
      await tester.ensureVisible(moreButton);
      await tester.pump();
      await tester.tap(moreButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Hapus dari Notes Read'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Hapus dari Notes Read?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AlertDialog tambah kategori bebas overflow', (tester) async {
      _useLandscape(tester);
      await tester.pumpWidget(_wrap(const MyNotesScreen()));
      await tester.pump();

      final addCategoryButton = find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.add),
      );
      await tester.tap(addCategoryButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Tambah Category'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
