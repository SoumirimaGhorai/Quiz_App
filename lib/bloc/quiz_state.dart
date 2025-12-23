

import '../model/quiz_model.dart';

abstract class QuizState {}

class QuizInitial extends QuizState {}

class QuizLoaded extends QuizState {
  final List<QuizModel> questions;
  final int index;
  final int score;
  final int timeLeft;
  final String? selectedAnswer;
  final bool isAnswered;

  QuizLoaded({
    required this.questions,
    required this.index,
    required this.score,
    required this.timeLeft,
    this.selectedAnswer,
    this.isAnswered = false,
  });
}

class QuizCompleted extends QuizState {
  final int score;
  QuizCompleted(this.score);
}
