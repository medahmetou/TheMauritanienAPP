import 'package:flutter/material.dart';
import 'package:the_mouritanien_app/features/services/api_service.dart';
import 'package:the_mouritanien_app/features/quiz/QuizHeader.dart';
import 'package:the_mouritanien_app/features/quiz/reponsesCard.dart';
import 'package:the_mouritanien_app/features/quiz/questionCard.dart';
import 'package:the_mouritanien_app/features/quiz/quiz_result_screen.dart';

class QuizScreen extends StatefulWidget {
  final int lessonId;
  final String lessonTitle;

  const QuizScreen({
    super.key,
    required this.lessonId,
    required this.lessonTitle,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<dynamic> questions = [];
  int currentIndex = 0;
  Map<int, int> selectedAnswers =
      {}; // question index → selected option index (0-based)
  bool showResults = false;
  int score = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  Future<void> _loadQuiz() async {
    try {
      final data = await QuizService.getQuizByLesson(widget.lessonId);
      setState(() {
        questions = data;
        isLoading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('خطأ في تحميل الاختبار: $e')));
      Navigator.pop(context);
    }
  }

  void _selectAnswer(int optionIndex) {
    setState(() {
      selectedAnswers[currentIndex] = optionIndex;
    });
  }

  void _nextOrFinish() {
    if (!selectedAnswers.containsKey(currentIndex)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('يرجى اختيار إجابة')));
      return;
    }

    if (currentIndex < questions.length - 1) {
      setState(() {
        currentIndex++;
      });
    } else {
      _calculateScore();
    }
  }

  void _calculateScore() {
    int correctCount = 0;
    for (int i = 0; i < questions.length; i++) {
      final selected = selectedAnswers[i];
      final correct = questions[i]['correct_answer'] as int;
      if (selected != null && (selected + 1) == correct) {
        correctCount++;
      }
    }

    setState(() {
      score = correctCount;
      showResults = true;
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ResultsPage(score: score, totalQuestions: questions.length),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.lessonTitle)),
        body: const Center(child: Text('لا يوجد أسئلة لهذا الدرس حالياً')),
      );
    }

    final currentQuestion = questions[currentIndex];
    final progress = (currentIndex + 1) / questions.length;
    final selected = selectedAnswers[currentIndex];

    return Scaffold(
      body: Column(
        children: [
          QuizHeader(
            progress: progress,
            current: currentIndex + 1,
            total: questions.length,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  QuestionCard(question: currentQuestion['question']),
                  const SizedBox(height: 32),
                  ...List.generate(currentQuestion['options'].length, (idx) {
                    final optionText = currentQuestion['options'][idx];
                    final isSelected = selected == idx;
                    final isCorrect =
                        showResults &&
                        (idx + 1 == currentQuestion['correct_answer']);
                    final isWrong = showResults && isSelected && !isCorrect;

                    return ReponsesCard(
                      reponse: optionText,
                      onTap: showResults ? null : () => _selectAnswer(idx),
                      isSelected: isSelected,
                      isCorrect: isCorrect,
                      showResult: showResults,
                    );
                  }),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _nextOrFinish,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      currentIndex == questions.length - 1
                          ? 'إنهاء الاختبار'
                          : 'التالي',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
