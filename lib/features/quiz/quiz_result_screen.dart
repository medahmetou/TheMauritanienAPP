import 'package:flutter/material.dart';

class ResultsPage extends StatelessWidget {
  final int score;
  final int totalQuestions;

  const ResultsPage({super.key, required this.score, required this.totalQuestions});

  @override
  Widget build(BuildContext context) {
    double percentage = score / totalQuestions;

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
                padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                child: Column(
                  children: [
                    Text(
                      getMessage(),
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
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
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); 
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("إعادة الاختبار"),
            ),
          ],
        ),
      ),
    );
  }
}
