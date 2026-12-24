import 'package:flutter/material.dart';
import 'models/note_model.dart';
import 'models/tunotes_models.dart';
import 'screens/dashboard_screen.dart';
import 'screens/detail_my_notes_screen.dart';
import 'screens/favorite_screen.dart';
import 'screens/login_screen.dart';
import 'screens/my_notes_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/reading_board_screen.dart';
import 'screens/reading_stats_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/study_detail_screen.dart';
import 'screens/study_form_screen.dart';
import 'screens/study_list_screen.dart';
import 'screens/update_notes_screen.dart';
import 'screens/upload_notes_screen.dart';
import 'theme/app_theme.dart';

// Titik masuk utama aplikasi Flutter (syarat PDF Indikator 6: main.dart tetap ringkas)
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
      theme: TuNotesTheme.buildLightTheme(),
      // SEMENTARA '/dashboard' untuk preview UI tanpa backend; kembalikan ke '/splash' saat API live
      initialRoute: '/dashboard',
      // Syarat PDF (Navigasi): daftar named routes untuk berpindah antar halaman
      routes: {
        '/splash': (_) => const SplashScreen(),
        '/register': (_) => const RegisterScreen(),
        '/login': (_) => const LoginScreen(),
        '/dashboard': (_) => const DashboardScreen(),
        '/my-notes': (_) => const MyNotesScreen(),
        '/study-list': (_) => const StudyListScreen(),
        '/notes-read': (_) => const ReadingBoardScreen(),
        '/reading-stats': (_) => const ReadingStatsScreen(),
        '/profile': (_) => const ProfileScreen(),
        '/favorites': (_) => const FavoriteScreen(),
      },
      // Menangani perpindahan halaman yang membawa data (arguments)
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
          case '/study-detail':
            final args = settings.arguments;
            if (args is CourseItem) {
              return MaterialPageRoute(
                settings: settings,
                builder: (_) => StudyDetailScreen(initialCourse: args),
              );
            }
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const StudyListScreen(),
            );
          case '/study-form':
            final args = settings.arguments;
            if (args is FormArgs) {
              return MaterialPageRoute(
                settings: settings,
                builder: (_) => StudyFormScreen(formArgs: args),
              );
            }
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const StudyListScreen(),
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
