// lib/features/assessment/assessment_screen.dart

import 'package:flutter/material.dart';
import 'package:the_mouritanien_app/features/assessment/widgets/assessment_option_card.dart';

class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({super.key});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  int currentPage = 0;
  int? selectedOption;

  final List<Map<String, dynamic>> questions = [
    {
      'question': 'ما هو هدفك من تعلم الفرنسية؟',
      'options': [
        'السفر والسياحة',
        'العمل والأعمال',
        'الدراسة والتعليم',
        'الهواية والثقافة',
        'أخرى',
      ],
    },
    {
      'question': 'كم مرة تود التعلم أسبوعيًا؟',
      'options': ['يوميًا', '3-5 أيام', 'يومين', 'يوم واحد', 'أقل من ذلك'],
    },
    {
      'question': 'ما هو مستواك الحالي في الفرنسية؟',
      'options': ['مبتدئ تمامًا', 'أعرف أساسيات', 'متوسط', 'متقدم'],
    },
    {
      'question': 'كم الوقت الذي تستطيع تخصيصه يوميًا؟',
      'options': [
        'أكثر من ساعة',
        '30-60 دقيقة',
        '15-30 دقيقة',
        'أقل من 15 دقيقة',
      ],
    },
    {
      'question': 'ما الذي يهمك أكثر في التعلم؟',
      'options': ['المحادثة', 'القراءة والكتابة', 'الاستماع', 'القواعد'],
    },
  ];

  void nextPage() {
    if (selectedOption == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار إجابة قبل المتابعة')),
      );
      return;
    }

    if (currentPage < questions.length - 1) {
      setState(() {
        currentPage++;
        selectedOption = null;
      });
    } else {
      // Go to result screen
      Navigator.pushNamed(context, '/assessmentResult');
    }
  }

  void previousPage() {
    if (currentPage > 0) {
      setState(() {
        currentPage--;
        selectedOption = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = questions[currentPage];

    return Scaffold(
      appBar: AppBar(
        title: const Text('تقييم مستواك'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Progress
              Text(
                'السؤال ${currentPage + 1} من ${questions.length}',
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: (currentPage + 1) / questions.length,
                backgroundColor: Colors.grey.shade300,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
              ),
              const SizedBox(height: 32),

              // Question
              Text(
                question['question'],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 32),

              // Options
              Expanded(
                child: ListView.builder(
                  itemCount: question['options'].length,
                  itemBuilder: (context, index) {
                    final option = question['options'][index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: AssessmentOptionCard(
                        title: option,
                        isSelected: selectedOption == index,
                        onTap: () {
                          setState(() {
                            selectedOption = index;
                          });
                        },
                      ),
                    );
                  },
                ),
              ),

              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: currentPage == 0 ? null : previousPage,
                    child: const Text('رجوع', style: TextStyle(fontSize: 18)),
                  ),
                  ElevatedButton(
                    onPressed: nextPage,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Text(
                      currentPage == questions.length - 1 ? 'إنهاء' : 'التالي',
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
