// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:proyek_asesment2_dppb/main.dart';

void main() {
  testWidgets('TuNotesApp menampilkan halaman register', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TuNotesApp());
    await tester.pumpAndSettle();

    expect(find.text('TuNotes'), findsOneWidget);
    expect(find.text('Create your student account'), findsOneWidget);
    expect(find.text('Register Now'), findsOneWidget);
  });
}
