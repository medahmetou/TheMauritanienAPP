import 'package:flutter/material.dart';
import 'QuizHeader.dart';
import 'questionCard.dart';
import 'reponsesCard.dart';
import 'question_model.dart';
import 'quiz_result_screen.dart';

class QuizPage extends StatefulWidget {
  @override
  _QuizPageState createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final List<Question> questions = [
    Question(
      text: "علاش نستخدم if",
      answers: ["نستخدموه الين يعود عندن شرط", "خيار2", "خيار3"],
      correctIndex: 0,
    ),
    Question(
      text: "شنه الفرق بين if و while",
      answers: ["خيار1", "الين نعود لاه نخزن متغير", "خيار3"],
      correctIndex: 1,
    ),
    Question(
      text: "شنهي فايدة List",
      answers: ["خيار1", "خيار2", "الين نعود لاه نكرُ أمر معين"],
      correctIndex: 2,
    ),
  ];

  int currentQuestionIndex = 0;
  int userScore = 0;
  int? selectedAnswerIndex; 
  bool isAnswered = false;

  int get totalQuestions => questions.length;

  @override
  Widget build(BuildContext context) {
    final currentQuestion = questions[currentQuestionIndex];

    return Scaffold(
      body: Column(
        children: [
          QuizHeader(
            progress: (currentQuestionIndex + 1) / totalQuestions,
            current: currentQuestionIndex + 1,
            total: totalQuestions,
          ),
          QuestionCard(question: currentQuestion.text),
          Column(
            children: currentQuestion.answers.asMap().entries.map((entry) {
              int index = entry.key;
              String answerText = entry.value;
              return ReponsesCard(
                reponse: answerText,
                isSelected: selectedAnswerIndex == index,
                isCorrect: index == currentQuestion.correctIndex,
                showResult: isAnswered,
                onTap: () {
                  if (isAnswered) return;
               setState(() {
                  selectedAnswerIndex = index;
    });
  },
);

            }).toList(),
          ),

          const Spacer(),

          // (Check Button)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
               onPressed: selectedAnswerIndex == null
    ? null
    : () {
        setState(() {
          if (!isAnswered) {
            if (selectedAnswerIndex == currentQuestion.correctIndex) {
              userScore++;
            }
            isAnswered = true;
          } else {
            if (currentQuestionIndex < questions.length - 1) {
              currentQuestionIndex++;
              selectedAnswerIndex = null;
              isAnswered = false;
            } else {

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ResultsPage(
        score: userScore,
        totalQuestions: totalQuestions,
      ),
    ),
  );
}

          }
        });
      },


                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),
               child: Text(
  !isAnswered
      ? "تحقق"
      : currentQuestionIndex == totalQuestions - 1
          ? "إنهاء"
          : "التالي",
),

              ),
            ),
          ),
        ],
      ),
    );
  }
}