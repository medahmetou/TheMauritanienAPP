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
  Map<int, int> selectedAnswers = {};
  bool showResults = false;
  int score = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    print(
      'DEBUG: QuizScreen initState - lessonId: ${widget.lessonId}, lessonTitle: ${widget.lessonTitle}',
    );
    _loadQuiz();
  }

  Future<void> _loadQuiz() async {
    try {
      print('DEBUG: Loading quiz for lesson ${widget.lessonId}');
      final data = await QuizService.getQuizByLesson(widget.lessonId);
      print('DEBUG: Quiz loaded, ${data.length} questions');
      setState(() {
        questions = data;
        isLoading = false;
      });
    } catch (e) {
      print('DEBUG: Error loading quiz: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('خطأ في تحميل الاختبار: $e')));
      Navigator.pop(context);
    }
  }

  void _selectAnswer(int optionIndex) {
    print('DEBUG: Selected answer $optionIndex for question $currentIndex');
    setState(() {
      selectedAnswers[currentIndex] = optionIndex;
    });
  }

  void _nextOrFinish() {
    if (!selectedAnswers.containsKey(currentIndex)) {
      print('DEBUG: No answer selected, showing warning');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('يرجى اختيار إجابة')));
      return;
    }

    if (currentIndex < questions.length - 1) {
      print('DEBUG: Moving to next question ${currentIndex + 1}');
      setState(() {
        currentIndex++;
      });
    } else {
      print('DEBUG: All questions answered, calculating score');
      _calculateScore();
    }
  }

  void _calculateScore() async {
    print('DEBUG: Starting score calculation');
    int correctCount = 0;
    for (int i = 0; i < questions.length; i++) {
      final selected = selectedAnswers[i];
      final correct = questions[i]['correct_answer'] as int;
      if (selected != null && (selected + 1) == correct) {
        correctCount++;
      }
    }

    print('DEBUG: Correct answers: $correctCount out of ${questions.length}');
    double percentage = correctCount / questions.length;
    print('DEBUG: Percentage: ${(percentage * 100).toStringAsFixed(1)}%');

    bool isPassed = percentage >= 0.8;
    print('DEBUG: Is passed? $isPassed');

    int? nextLessonIdResult = null;

    if (isPassed) {
      try {
        print(
          'DEBUG: User passed, marking lesson ${widget.lessonId} as completed',
        );

        // Try to mark lesson as completed
        print(
          'DEBUG: Calling ApiService.markLessonCompleted(${widget.lessonId})',
        );
        final response = await ApiService.markLessonCompleted(widget.lessonId);
        print('DEBUG: markLessonCompleted response: $response');

        // Check if next_lesson_id is in response
        if (response != null && response.containsKey('next_lesson_id')) {
          nextLessonIdResult = response['next_lesson_id'];
          print('DEBUG: Got next_lesson_id from response: $nextLessonIdResult');
        } else {
          print('DEBUG: No next_lesson_id in response, trying getNextLessonId');
          nextLessonIdResult = await ApiService.getNextLessonId(
            widget.lessonId,
          );
          print('DEBUG: getNextLessonId result: $nextLessonIdResult');
        }
      } catch (e) {
        print('DEBUG: Error in markLessonCompleted: $e');
      }
    } else {
      print(
        'DEBUG: User failed (score < 80%), nextLessonIdResult remains null',
      );
    }

    print('DEBUG: Final nextLessonIdResult: $nextLessonIdResult');
    print(
      'DEBUG: Navigating to ResultsPage with score=$correctCount, total=${questions.length}, nextLessonId=$nextLessonIdResult',
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultsPage(
          lessonId: widget.lessonId,
          score: correctCount,
          totalQuestions: questions.length,
          nextLessonId: nextLessonIdResult,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      print('DEBUG: Building loading screen');
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (questions.isEmpty) {
      print('DEBUG: Building empty quiz screen');
      return Scaffold(
        appBar: AppBar(title: Text(widget.lessonTitle)),
        body: const Center(child: Text('لا يوجد أسئلة لهذا الدرس حالياً')),
      );
    }

    final currentQuestion = questions[currentIndex];
    final progress = (currentIndex + 1) / questions.length;
    final selected = selectedAnswers[currentIndex];

    print(
      'DEBUG: Building quiz screen - question ${currentIndex + 1}/${questions.length}',
    );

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
