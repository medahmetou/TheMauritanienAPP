import 'package:flutter/material.dart';
import 'package:the_mouritanien_app/routes/app_routes.dart';
import 'package:the_mouritanien_app/features/services/api_service.dart';

class ResultsPage extends StatelessWidget {
  final int score;
  final int totalQuestions;
  final int lessonId;
  final int? nextLessonId;

  const ResultsPage({
    super.key,
    required this.score,
    required this.totalQuestions,
    required this.lessonId,
    this.nextLessonId,
  });

  @override
  Widget build(BuildContext context) {
    print('DEBUG ResultsPage: Building with:');
    print('DEBUG ResultsPage: score=$score, totalQuestions=$totalQuestions');
    print('DEBUG ResultsPage: lessonId=$lessonId, nextLessonId=$nextLessonId');

    double percentage = score / totalQuestions;
    bool isPassed = percentage >= 0.8;

    print(
      'DEBUG ResultsPage: percentage=${(percentage * 100).toStringAsFixed(1)}%',
    );
    print('DEBUG ResultsPage: isPassed=$isPassed');

    Color getColor() {
      if (percentage >= 0.8) return Colors.green;
      if (percentage >= 0.5) return Colors.orange;
      return Colors.red;
    }

    String getMessage() {
      if (percentage >= 0.8) return "عمل رائع! 🎉";
      if (percentage >= 0.5) return "حسنًا، يمكنك التحسين 👍";
      return "حاول مرة أخرى 😢";
    }

    // Fire & forget — mark as completed if passed
    if (isPassed) {
      print('DEBUG ResultsPage: User passed, calling markLessonCompleted');
      ApiService.markLessonCompleted(lessonId);
    } else {
      print('DEBUG ResultsPage: User failed, not calling markLessonCompleted');
    }

    print(
      'DEBUG ResultsPage: Should show Next Lesson button? ${isPassed && nextLessonId != null}',
    );
    print('DEBUG ResultsPage: Condition 1 (isPassed): $isPassed');
    print(
      'DEBUG ResultsPage: Condition 2 (nextLessonId != null): ${nextLessonId != null}',
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("نتيجة الاختبار"),
        backgroundColor: getColor(),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Card(
              color: getColor().withOpacity(0.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 40,
                  horizontal: 20,
                ),
                child: Column(
                  children: [
                    Text(
                      getMessage(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      "لقد أجبت على $score من $totalQuestions بشكل صحيح",
                      style: const TextStyle(fontSize: 20),
                    ),
                    const SizedBox(height: 20),
                    LinearProgressIndicator(
                      value: percentage,
                      color: getColor(),
                      backgroundColor: Colors.grey.shade300,
                      minHeight: 10,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),

            // Retry Test Button
            ElevatedButton(
              onPressed: () {
                print('DEBUG ResultsPage: Retry button pressed');
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("إعادة الاختبار"),
            ),

            const SizedBox(height: 16),

            // Dashboard Button - ALWAYS SHOW
            ElevatedButton(
              onPressed: () {
                print('DEBUG ResultsPage: Dashboard button pressed');
                Navigator.pushReplacementNamed(context, Routes.dashboard);
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.blueGrey,
              ),
              child: const Text("العودة للرئيسية"),
            ),

            // DEBUG TEST Button
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                print('DEBUG TEST: Testing next lesson fetch');
                ApiService.getNextLessonId(lessonId).then((value) {
                  print('DEBUG TEST: getNextLessonId result: $value');
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Next Lesson ID: ${value ?? "NULL"}'),
                    ),
                  );
                });
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.purple,
              ),
              child: const Text("DEBUG: Test Next Lesson Fetch"),
            ),

            // Show Next Lesson button ONLY if passed AND nextLessonId exists
            if (isPassed && nextLessonId != null) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  print(
                    'DEBUG ResultsPage: Next Lesson button pressed, nextLessonId: $nextLessonId',
                  );
                  Navigator.pushReplacementNamed(
                    context,
                    Routes.lessonView,
                    arguments: {'lesson_id': nextLessonId},
                  );
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.blue,
                ),
                child: const Text("الدرس التالي"),
              ),
            ] else ...[
              // Show debug info when button is NOT shown
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'DEBUG: Next Lesson button condition: isPassed=$isPassed, nextLessonId=$nextLessonId',
                  style: const TextStyle(fontSize: 12, color: Colors.red),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
