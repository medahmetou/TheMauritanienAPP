// splash_screen.dart - Fully corrected, astonishing & professional version
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart'; // make sure this is added: flutter pub add flutter_animate
import '../../core/constants/app_assets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // Auto navigate after 5 seconds
    Future.delayed(const Duration(seconds: 5), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/onboarding');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0A6DB0), // Deep vibrant blue
              Color(0xFF053E66), // Dark ocean
              Color(0xFF001F3F), // Almost black-blue (premium depth)
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Subtle animated background using logo
              Positioned.fill(
                child: Opacity(
                  opacity: 0.15,
                  child:
                      Image.asset(
                            AppAssets.logo,
                            fit: BoxFit.cover,
                            color: Colors.white,
                          )
                          .animate()
                          .fadeIn(duration: 2000.ms)
                          .scale(
                            begin: const Offset(0.8, 0.8),
                            end: const Offset(1.1, 1.1),
                            duration: 8000.ms,
                            curve: Curves.easeInOut,
                          ),
                ),
              ),

              // Main content - centered vertically
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 2),

                  // Logo with glow + entrance animation
                  Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withOpacity(0.5),
                              blurRadius: 40,
                              spreadRadius: 10,
                            ),
                            BoxShadow(
                              color: const Color(0xFF00D4FF).withOpacity(0.4),
                              blurRadius: 60,
                              spreadRadius: 20,
                            ),
                          ],
                        ),
                        child: Image.asset(
                          AppAssets.logo,
                          width: 220,
                          height: 220,
                          fit: BoxFit.contain,
                        ),
                      )
                      .animate()
                      .fadeIn(delay: 300.ms, duration: 1200.ms)
                      .scale(
                        begin: const Offset(0.6, 0.6),
                        end: const Offset(1.0, 1.0),
                        curve: Curves.elasticOut,
                      )
                      .shimmer(
                        duration: 1800.ms,
                        color: Colors.white.withOpacity(0.3),
                      ),

                  const SizedBox(height: 40),

                  // Arabic title - elegant + staggered animation
                  const Text(
                        'تعلم البرمجة بالحسانية',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.2,
                          shadows: [
                            Shadow(
                              blurRadius: 20,
                              color: Colors.black45,
                              offset: Offset(3, 3),
                            ),
                          ],
                        ),
                      )
                      .animate()
                      .fadeIn(delay: 800.ms, duration: 1000.ms)
                      .slideY(begin: 0.3, end: 0),

                  const SizedBox(height: 12),

                  const Text(
                        'خطوة بخطوة نحو الاحتراف',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: Colors.white70,
                          letterSpacing: 1.1,
                        ),
                      )
                      .animate()
                      .fadeIn(delay: 1400.ms, duration: 900.ms)
                      .slideY(begin: 0.3, end: 0),

                  const Spacer(flex: 3),

                  // Powered by - subtle fade
                  const Padding(
                    padding: EdgeInsets.only(bottom: 24),
                    child: Text(
                      'Powered by MouriLingo',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ).animate(delay: 2000.ms).fadeIn(duration: 1200.ms),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
