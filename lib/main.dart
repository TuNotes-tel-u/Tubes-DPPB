import 'package:flutter/material.dart';
import 'models/note_model.dart';
import 'models/reading.dart';
import 'models/tunotes_models.dart';
import 'screens/dashboard_screen.dart';
import 'screens/detail_my_notes_screen.dart';
import 'screens/entry_detail_screen.dart';
import 'screens/entry_form_screen.dart';
import 'screens/login_screen.dart';
import 'screens/my_notes_screen.dart';
import 'screens/notes_ai_screen.dart';
import 'screens/reading_board_screen.dart';
import 'screens/reading_detail_screen.dart';
import 'screens/reading_form_screen.dart';
import 'screens/reading_stats_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/study_detail_screen.dart';
import 'screens/study_form_screen.dart';
import 'screens/study_list_screen.dart';
import 'screens/update_notes_screen.dart';
import 'screens/upload_notes_screen.dart';
import 'theme/app_theme.dart';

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
      initialRoute: '/splash',
      routes: {
        '/splash': (_) => const SplashScreen(),
        '/register': (_) => const RegisterScreen(),
        '/login': (_) => const LoginScreen(),
        '/dashboard': (_) => const DashboardScreen(),
        '/my-notes': (_) => const MyNotesScreen(),
        '/study-list': (_) => const StudyListScreen(),
        '/notes-read': (_) => const ReadingBoardScreen(),
        '/reading-stats': (_) => const ReadingStatsScreen(),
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
          case '/notes-ai':
            final args = settings.arguments;
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => NotesAiScreen(
                initialNote: args is EntryDetailArgs ? args : null,
              ),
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
            if (args is CourseFormArgs) {
              return MaterialPageRoute(
                settings: settings,
                builder: (_) => StudyFormScreen(args: args),
              );
            }
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const StudyListScreen(),
            );
          case '/entry-form':
            final args = settings.arguments;
            if (args is EntryFormArgs) {
              return MaterialPageRoute(
                settings: settings,
                builder: (_) => EntryFormScreen(args: args),
              );
            }
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const StudyListScreen(),
            );
          case '/entry-detail':
            final args = settings.arguments;
            if (args is EntryDetailArgs) {
              return MaterialPageRoute(
                settings: settings,
                builder: (_) => EntryDetailScreen(args: args),
              );
            }
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const StudyListScreen(),
            );
          case '/reading-form':
            return MaterialPageRoute<List<Reading>>(
              settings: settings,
              builder: (_) => const ReadingFormScreen(),
            );
          case '/reading-detail':
            final args = settings.arguments;
            if (args is Reading) {
              return MaterialPageRoute(
                settings: settings,
                builder: (_) => ReadingDetailScreen(reading: args),
              );
            }
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const ReadingBoardScreen(),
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
