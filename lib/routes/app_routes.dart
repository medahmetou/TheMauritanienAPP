import 'package:flutter/material.dart';
import 'package:the_mouritanien_app/features/assessment/assessment_result_screen.dart';
import 'package:the_mouritanien_app/features/dashboard/course_list.dart'; // Fixed import
import 'package:the_mouritanien_app/features/splash/splash_screen.dart';
import 'package:the_mouritanien_app/features/onboarding/onboarding_flutter.dart';
import 'package:the_mouritanien_app/features/assessment/assessment_screen.dart';
import 'package:the_mouritanien_app/features/auth/login_screen.dart';
import 'package:the_mouritanien_app/features/auth/signup_screen.dart';
import 'package:the_mouritanien_app/features/dashboard/dashboard_screen.dart';
import 'package:the_mouritanien_app/features/lessons/lessons_list_screen.dart';
import 'package:the_mouritanien_app/features/lessons/lesson_view_screen.dart';
import 'package:the_mouritanien_app/features/quiz/quiz_screen.dart';
import 'package:the_mouritanien_app/features/quiz/quiz_result_screen.dart';
import 'package:the_mouritanien_app/features/profile/profile_screen.dart';
import 'package:the_mouritanien_app/features/leaderboard/leaderboard_screen.dart';
import 'package:the_mouritanien_app/features/progress/progress_screen.dart';

class Routes {
  static const String courseList = '/course-list';
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String assessment = '/assessment';
  static const String assessmentResult = '/assessment-result';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String dashboard = '/dashboard';
  static const String lessons = '/lessons';
  static const String lessonView = '/lesson-view';
  static const String quiz = '/quiz';
  static const String quizResult = '/quiz-result';
  static const String profile = '/profile';
  static const String leaderboard = '/leaderboard';
  static const String progress = '/progress';
}

Map<String, WidgetBuilder> getAppRoutes() {
  return {
    Routes.courseList: (_) => const CourseListScreen(),
    Routes.splash: (_) => const SplashScreen(),
    Routes.onboarding: (_) => const OnboardingFlutterScreen(),
    Routes.assessment: (_) => const AssessmentScreen(),
    Routes.login: (_) => const LoginScreen(),
    Routes.signup: (_) => const SignupScreen(),
    Routes.dashboard: (_) => const DashboardScreen(),
    Routes.profile: (_) => const ProfileScreen(),
    Routes.leaderboard: (_) => const LeaderboardScreen(),
    Routes.progress: (_) => const ProgressScreen(),

    // Dynamic routes with arguments
    Routes.assessmentResult: (context) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final level = args?['level'] as String? ?? 'مبتدئ';
      return AssessmentResultScreen(level: level);
    },

    Routes.lessons: (context) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      return LessonsListScreen(
        courseId: args?['course_id'] as int?,
        highlightLessonId: args?['highlight_lesson_id'] as int?,
      );
    },

    Routes.lessonView: (context) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final lessonId = args?['lesson_id'] as int?;

      if (lessonId == null || lessonId <= 0) {
        return Scaffold(
          body: Center(
            child: Text(
              'خطأ: لم يتم تحديد الدرس\nيرجى العودة واختيار درس صحيح',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.red),
            ),
          ),
        );
      }

      return LessonViewScreen(lessonId: lessonId);
    },

    Routes.quiz: (context) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final lessonId = args?['lesson_id'] as int? ?? 1;
      final lessonTitle = args?['lesson_title'] as String? ?? 'اختبار';

      return QuizScreen(lessonId: lessonId, lessonTitle: lessonTitle);
    },

    Routes.quizResult: (context) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final score = args?['score'] as int? ?? 0;
      final totalQuestions = args?['totalQuestions'] as int? ?? 1;
      final lessonId = args?['lessonId'] as int? ?? 1;
      final nextLessonId = args?['nextLessonId'] as int?;

      return ResultsPage(
        score: score,
        totalQuestions: totalQuestions,
        lessonId: lessonId,
        nextLessonId: nextLessonId,
      );
    },
  };
}
