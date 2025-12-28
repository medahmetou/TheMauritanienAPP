import 'package:flutter/widgets.dart';
import 'package:the_mouritanien_app/features/assessment/assessment_result_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/assessment/assessment_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/signup_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/lessons/lessons_list_screen.dart';
import '../features/lessons/lesson_view_screen.dart';
import '../features/quiz/quiz_screen.dart';
import '../features/quiz/quiz_result_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/leaderboard/leaderboard_screen.dart';
import '../features/progress/progress_screen.dart';

class Routes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String assessment = '/assessment';
  static const String assessmentResult = '/assessmentResult';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String dashboard = '/dashboard';
  static const String lessons = '/lessons';
  static const String lessonView = '/lesson';
  static const String quiz = '/quiz';
  static const String quizResult = '/quizResult';
  static const String profile = '/profile';
  static const String leaderboard = '/leaderboard';
  static const String progress = '/progress';
}

final Map<String, WidgetBuilder> appRoutes = {
  Routes.splash: (_) => const SplashScreen(),
  Routes.onboarding: (_) => const OnboardingScreen(),
  Routes.assessment: (_) => const AssessmentScreen(),
  Routes.assessmentResult: (_) => const AssessmentResultScreen(),
  Routes.login: (_) => const LoginScreen(),
  Routes.signup: (_) => const SignupScreen(),
  Routes.dashboard: (_) => const DashboardScreen(),
  Routes.lessons: (_) => const LessonsListScreen(),
  Routes.lessonView: (_) => const LessonViewScreen(),
  Routes.quiz: (_) => const QuizScreen(),
  Routes.quizResult: (_) => const QuizResultScreen(),
  Routes.profile: (_) => const ProfileScreen(),
  Routes.leaderboard: (_) => const LeaderboardScreen(),
  Routes.progress: (_) => const ProgressScreen(),
};
