import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart'; // Add this import
import 'package:the_mouritanien_app/providers/course_provider.dart'; // Add this import
import 'core/theme/app_theme.dart';
import 'routes/app_routes.dart';
import 'features/profile/profile_screen.dart';
import 'features/quiz/quiz_screen.dart';
import 'features/quiz/quiz_result_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CourseProvider()), // Add this
      ],
      child: const MouritanienApp(),
    ),
  );
}

class MouritanienApp extends StatelessWidget {
  const MouritanienApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'الموريتاني',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      initialRoute: Routes.splash,
      routes: getAppRoutes(),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
    );
  }
}
