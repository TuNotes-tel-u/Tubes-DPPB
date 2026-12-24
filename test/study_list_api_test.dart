import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyek_asesment2_dppb/main.dart';
import 'package:proyek_asesment2_dppb/services/study_list_service.dart';
import 'package:proyek_asesment2_dppb/services/token_storage.dart';

import 'fake_api.dart';

void main() {
  late FakeApi api;
  setUp(() => api = FakeApi());

  Future<void> openApp(WidgetTester tester, {String? token}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    api.install(token: token);
    await tester.pumpWidget(const TuNotesApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  }

  Future<void> openRoute(WidgetTester tester, String name) async {
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed(name);
    await tester.pumpAndSettle();
  }

  testWidgets('login gagal lalu berhasil, logout menghapus token', (
    tester,
  ) async {
    await openApp(tester);
    await openRoute(tester, '/login');

    await tester.enterText(find.byType(TextField).first, 'tes@a.id');
    await tester.enterText(find.byType(TextField).last, 'salah');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Email atau password salah.'), findsOneWidget);
    expect(await TokenStorage.accessToken(), isNull);

    await tester.enterText(find.byType(TextField).last, 'rahasia123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(await TokenStorage.accessToken(), 'token-1');

    await tester.tap(find.byIcon(Icons.person_rounded).last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Keluar (Logout)'));
    await tester.tap(find.text('Keluar (Logout)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    expect(await TokenStorage.accessToken(), isNull);
    expect(
      find.text('Enter your credentials to access your account'),
      findsOneWidget,
    );
  });

  testWidgets('mata kuliah: tambah, edit, hapus', (tester) async {
    await openApp(tester, token: 'token-1');
    await openRoute(tester, '/study-list');
    expect(find.text('Kalkulus II'), findsOneWidget);

    await tester.tap(find.text('Tambah Mata Kuliah'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Fisika');
    await tester.enterText(find.byType(TextFormField).at(1), 'FIS101');
    await tester.ensureVisible(find.text('Tambahkan'));
    await tester.tap(find.text('Tambahkan'));
    await tester.pumpAndSettle();
    expect(find.text('Fisika'), findsOneWidget);
    expect(api.courses.last['semester_id'], 1);

    await tester.tap(find.byIcon(Icons.more_vert_rounded).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Fisika Dasar');
    await tester.ensureVisible(find.text('Simpan Perubahan'));
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();
    expect(find.text('Fisika Dasar'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert_rounded).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Fisika Dasar'), findsNothing);
    expect(api.courses, hasLength(1));
  });

  testWidgets('catatan dan tugas: tambah, edit, selesai, hapus', (
    tester,
  ) async {
    await openApp(tester, token: 'token-1');
    await openRoute(tester, '/study-list');
    await tester.tap(find.text('Kalkulus II'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Integral'));
    await tester.tap(find.text('Integral'));
    await tester.pumpAndSettle();
    expect(find.text('Isi catatan'), findsOneWidget);
    await tester.tap(find.byTooltip('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Turunan');
    await tester.tap(find.text('Simpan Perubahan'));
    await tester.pumpAndSettle();
    expect(find.text('Turunan'), findsOneWidget);
    await tester.tap(find.byTooltip('Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada catatan'), findsOneWidget);

    await tester.tap(find.text('Tugas (0)'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Tambah'));
    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Latihan 1');
    await tester.tap(find.text('Tambahkan'));
    await tester.pumpAndSettle();
    expect(find.text('Tugas (1)'), findsOneWidget);
    await tester.ensureVisible(find.byTooltip('Tandai selesai'));
    await tester.tap(find.byTooltip('Tandai selesai'));
    await tester.pumpAndSettle();
    expect(api.entries.single['is_done'], isTrue);
  });

  test('token kedaluwarsa: refresh sekali untuk request bersamaan', () async {
    api
      ..validToken = 'token-2'
      ..install(token: 'token-1');
    await Future.wait([
      StudyListService.fetchCourses(),
      StudyListService.fetchSemesters(),
    ]);
    final refreshes = api.requests.where((r) => r.url.path.endsWith('refresh'));
    expect(refreshes, hasLength(1));
    expect(await TokenStorage.accessToken(), 'token-2');
  });

  testWidgets('sesi habis kembali ke login', (tester) async {
    await openApp(tester, token: 'token-1');
    api
      ..validToken = 'lain'
      ..refreshWorks = false;
    await openRoute(tester, '/study-list');
    expect(
      find.text('Enter your credentials to access your account'),
      findsOneWidget,
    );
    expect(await TokenStorage.accessToken(), isNull);
  });
}
