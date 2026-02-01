// lib/features/assessment/assessment_screen.dart
import 'package:flutter/material.dart';
import 'package:the_mouritanien_app/features/services/api_service.dart';
import 'package:the_mouritanien_app/features/assessment/widgets/assessment_option_card.dart';
import 'package:the_mouritanien_app/routes/app_routes.dart';

class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({super.key});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  int currentPage = 0;
  List<Map<String, dynamic>> questions = [];
  Map<int, int> selections = {};
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchQuestions();
  }

  Future<void> _fetchQuestions() async {
    try {
      final fetched = await ApiService.getAssessmentQuestions();
      // Optional: print for debugging (you can remove later)
      // print('Fetched questions: $fetched');
      setState(() {
        questions = List<Map<String, dynamic>>.from(fetched);
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  // ── Updated to match real backend field names ──
  String _getQuestionText(Map<String, dynamic> q) {
    return q['question_text']?.toString() ?? 'سؤال غير متاح';
  }

  List<String> _getOptions(Map<String, dynamic> q) {
    final optionsData = q['options'];

    if (optionsData == null || optionsData is! List) {
      return [];
    }

    return optionsData
        .map((item) {
          if (item is Map<String, dynamic>) {
            return item['option_text']?.toString() ?? 'خيار غير متاح';
          }
          return item?.toString() ?? 'خيار غير متاح';
        })
        .cast<String>()
        .toList();
  }

  String _getQuestionKey(Map<String, dynamic> q, int fallbackIndex) {
    return q['key']?.toString() ?? 'q_$fallbackIndex';
  }

  void nextPage() {
    if (selections[currentPage] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار إجابة قبل المتابعة')),
      );
      return;
    }

    if (currentPage < questions.length - 1) {
      setState(() {
        currentPage++;
      });
    } else {
      _submitAssessment();
    }
  }

  Future<void> _submitAssessment() async {
    try {
      final answers = <Map<String, String>>[];

      for (int i = 0; i < questions.length; i++) {
        final selIndex = selections[i];
        if (selIndex == null) continue;

        final q = questions[i];
        final options = _getOptions(q);

        if (selIndex >= options.length) continue;

        answers.add({'key': _getQuestionKey(q, i), 'value': options[selIndex]});
      }

      final response = await ApiService.submitAssessment(answers);
      final level = (response['determined_level'] as String?) ?? 'مبتدئ';

      if (!mounted) return;
      print("Sending to submit endpoint:");
      print(answers); // ← the list you're sending

      Navigator.pushReplacementNamed(
        context,
        Routes.assessmentResult, // ← use the constant!
        arguments: {'level': level},
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('خطأ في إرسال التقييم: $e')));
    }
  }

  void previousPage() {
    if (currentPage > 0) {
      setState(() {
        currentPage--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (errorMessage != null) {
      return Scaffold(body: Center(child: Text('خطأ: $errorMessage')));
    }

    if (questions.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('لا توجد أسئلة متاحة حالياً')),
      );
    }

    final currentQuestion = questions[currentPage];
    final questionText = _getQuestionText(currentQuestion);
    final options = _getOptions(currentQuestion);

    return Scaffold(
      appBar: AppBar(
        title: const Text('تقييم مستواك'),
        // In the AppBar of profile_screen.dart, change:
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Instead of popping, navigate to dashboard
            Navigator.pushReplacementNamed(context, Routes.dashboard);
          },
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Progress indicator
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

              // Question text
              Text(
                questionText,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 32),

              // Options list
              Expanded(
                child: ListView.builder(
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: AssessmentOptionCard(
                        title: options[index],
                        isSelected: selections[currentPage] == index,
                        onTap: () {
                          setState(() {
                            selections[currentPage] = index;
                          });
                        },
                      ),
                    );
                  },
                ),
              ),

              // Navigation buttons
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
