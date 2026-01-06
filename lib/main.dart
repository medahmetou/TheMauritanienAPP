import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_routes.dart';

void main() {
  runApp(const MouritanienApp());
}

class MouritanienApp extends StatelessWidget {
  const MouritanienApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'الموريتاني',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      initialRoute: Routes.onboarding,
      routes: appRoutes,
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
