abstract class QuizEvent {}

class LoadQuizEvent extends QuizEvent {}

class AnswerSelectedEvent extends QuizEvent {
  final String answer;
  AnswerSelectedEvent(this.answer);
}

class TimerTickEvent extends QuizEvent {}
