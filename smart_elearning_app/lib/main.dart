import 'package:flutter/material.dart';

import 'config/app_secrets.dart';
import 'config/firebase_config.dart';
import 'models/assessment_model.dart';
import 'models/course_model.dart';
import 'models/lesson_model.dart';
import 'models/user_model.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/staff/staff_dashboard.dart';
import 'screens/student/ai_assessment_screen.dart';
import 'screens/student/assessment_completion_screen.dart';
import 'screens/student/course_detail_screen.dart';
import 'screens/student/dashboard_screen.dart';
import 'screens/student/quiz_results_screen.dart';
import 'screens/student/quiz_screen.dart';
import 'screens/student/video_lesson_screen.dart';
import 'services/ai_quiz_service.dart';
import 'services/auth_service.dart';
import 'services/student_video_chatbot_service.dart';
import 'services/video_analysis_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await initializeFirebase();

  // ✅ Initialize Groq API key for chatbot and video analysis
  StudentVideoChatabotService.apiKey = AppSecrets.groqApiKey;
  VideoAnalysisService.apiKey = AppSecrets.groqApiKey;

  // Initialize AuthService to load stored token and user data
  await AuthService.init();

  runApp(const SmartELearningApp());
}

class SmartELearningApp extends StatefulWidget {
  const SmartELearningApp({super.key});

  @override
  State<SmartELearningApp> createState() => _SmartELearningAppState();
}

class _SmartELearningAppState extends State<SmartELearningApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _setTheme(bool isDarkMode) {
    setState(() {
      _themeMode = isDarkMode ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Smart E-Learning App',
        debugShowCheckedModeBanner: false,
        themeMode: _themeMode,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        // Route based on authentication status
        home: AuthService.isLoggedIn ? _getHomeScreen() : const LoginScreen(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/signup': (context) => const SignupScreen(),
          '/dashboard': (context) {
            final user = ModalRoute.of(context)!.settings.arguments! as User;
            return StudentDashboard(
              user: user,
              onThemeChanged: _setTheme,
            );
          },
          '/staff-dashboard': (context) => const StaffDashboard(),
          '/course-detail': (context) {
            final course =
                ModalRoute.of(context)!.settings.arguments! as Course;
            return CourseDetailScreen(course: course);
          },
          '/video-lesson': (context) {
            // Retrieve Lesson from arguments
            final arguments = ModalRoute.of(context)!.settings.arguments;
            if (arguments is Lesson) {
              return VideoLessonScreen(lesson: arguments);
            }
            // Fallback - this shouldn't happen in normal flow
            return const Scaffold(
              body: Center(child: Text('Error loading lesson')),
            );
          },
          '/quiz': (context) => const QuizScreen(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/video-lesson') {
            final lesson = settings.arguments! as Lesson;
            return MaterialPageRoute(
              builder: (context) => VideoLessonScreen(lesson: lesson),
            );
          }
          if (settings.name == '/course-detail') {
            final course = settings.arguments! as Course;
            return MaterialPageRoute(
              builder: (context) => CourseDetailScreen(course: course),
            );
          }
          if (settings.name == '/assessment-completion') {
            final lesson = settings.arguments! as Lesson;
            return MaterialPageRoute(
              builder: (context) => AssessmentCompletionScreen(lesson: lesson),
            );
          }
          if (settings.name == '/ai-assessment') {
            final assessment = settings.arguments! as Assessment;
            return MaterialPageRoute(
              builder: (context) => AIAssessmentScreen(assessment: assessment),
            );
          }
          if (settings.name == '/quiz_results') {
            final args = settings.arguments as Map<String, dynamic>?;
            if (args != null) {
              return MaterialPageRoute(
                builder: (context) => QuizResultsScreen(
                  score: args['score'],
                  total: args['total'],
                  questions: (args['questions'] as List).cast<QuizQuestion>(),
                  userAnswers: (args['userAnswers'] as List).cast<int?>(),
                  videoTitle: args['videoTitle'],
                  apiKey: args['apiKey'],
                ),
              );
            }
          }
          return null;
        },
      );

  /// Get the appropriate home screen based on user role
  Widget _getHomeScreen() {
    final currentUser = AuthService.currentUser;

    if (currentUser == null) {
      return const LoginScreen();
    }

    final role = currentUser['role'] ?? 'Student';

    // Create User object from stored data
    final user = User(
      id: currentUser['id'] ?? '',
      name: currentUser['name'] ?? '',
      email: currentUser['email'] ?? '',
      role: role,
    );

    if (role == 'Staff' || role == 'Admin') {
      return const StaffDashboard();
    } else {
      return StudentDashboard(
        user: user,
        onThemeChanged: _setTheme,
      );
    }
  }
}
