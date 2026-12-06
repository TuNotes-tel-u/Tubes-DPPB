import 'package:flutter/material.dart';
import 'models/note_model.dart';
import 'screens/register_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/my_notes_screen.dart';
import 'screens/detail_my_notes_screen.dart';
import 'screens/upload_notes_screen.dart';
import 'screens/update_notes_screen.dart';

void main() {
  runApp(const TuNotesApp());
}

class TuNotesApp extends StatelessWidget {
  const TuNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TuNotes',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
        useMaterial3: true,
      ),
      initialRoute: '/register',
      // Screen tanpa argumen didaftarkan di tabel routes,
      // screen yang menerima arguments tetap lewat onGenerateRoute.
      routes: {
        '/register': (_) => const RegisterScreen(),
        '/login': (_) => const LoginScreen(),
        '/dashboard': (_) => const DashboardScreen(),
        '/my-notes': (_) => const MyNotesScreen(),
      },
      onGenerateRoute: (RouteSettings settings) {
        switch (settings.name) {
          case '/detail-my-notes':
            final categoryName =
                settings.arguments as String? ?? 'Discrete Mathematics';
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => DetailMyNotesScreen(categoryName: categoryName),
            );
          case '/upload-notes':
            final initialCategory = settings.arguments as String?;
            return MaterialPageRoute(
              settings: settings,
              builder: (_) =>
                  UploadNotesScreen(initialCategory: initialCategory),
            );
          case '/update-notes':
            final note = settings.arguments as Note;
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => UpdateNotesScreen(note: note),
            );
          default:
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const DashboardScreen(),
            );
        }
      },
    );
  }
}