import 'package:flutter/material.dart';
import 'package:the_mouritanien_app/routes/app_routes.dart';

class QuizHeader extends StatelessWidget {
  final double progress;
  final int current;
  final int total;

  const QuizHeader({
    super.key,
    required this.progress,
    required this.current,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.close, color: Colors.grey, size: 28),
              onPressed: () {
                Navigator.pop(context);
              },
            ),

            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  backgroundColor: Colors.grey[200],
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(left: 12, right: 8),
              child: Text(
                '$current/$total',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
