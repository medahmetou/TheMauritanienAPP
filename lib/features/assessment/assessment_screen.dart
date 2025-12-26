import 'package:flutter/material.dart';

class AssessmentScreen extends StatelessWidget {
  const AssessmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('معلوماتك')),
      body: const Center(child: Text('نساعدك على تخصيص تجربة التعلم')),
    );
  }
}
