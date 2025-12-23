
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/database/quiz_db.dart';
import 'quiz_event.dart';
import 'quiz_state.dart';

class QuizBloc extends Bloc<QuizEvent, QuizState> {
  final QuizDB db;
  Timer? timer;

  QuizBloc(this.db) : super(QuizInitial()) {
    on<LoadQuizEvent>(_loadQuiz);
    on<TimerTickEvent>(_onTimerTick);
    on<AnswerSelectedEvent>(_onAnswer);
  }

  void _startTimer(Emitter emit, QuizLoaded state) {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      add(TimerTickEvent());
    });
  }

  void _loadQuiz(LoadQuizEvent event, Emitter emit) async {
    await db.insertDefaultQuestions();
    final questions = await db.getQuestions();

    final state = QuizLoaded(
      questions: questions,
      index: 0,
      score: 0,
      timeLeft: 10,
    );

    emit(state);
    _startTimer(emit, state);
  }

  void _onTimerTick(TimerTickEvent event, Emitter emit) {
    final state = this.state as QuizLoaded;

    if (state.isAnswered) return;

    if (state.timeLeft == 1) {
      add(AnswerSelectedEvent(''));
    } else {
      emit(
        QuizLoaded(
          questions: state.questions,
          index: state.index,
          score: state.score,
          timeLeft: state.timeLeft - 1,
          selectedAnswer: state.selectedAnswer,
          isAnswered: state.isAnswered,
        ),
      );
    }
  }


  void _onAnswer(AnswerSelectedEvent event, Emitter emit) async {
    final state = this.state as QuizLoaded;
    timer?.cancel();

    final correct = state.questions[state.index].correctAnswer;
    int score = state.score;

    if (event.answer == correct) score++;

    emit(QuizLoaded(
      questions: state.questions,
      index: state.index,
      score: score,
      timeLeft: state.timeLeft,
      selectedAnswer: event.answer,
      isAnswered: true,
    ));

    await Future.delayed(const Duration(seconds: 1));

    if (state.index + 1 < state.questions.length) {
      final next = QuizLoaded(
        questions: state.questions,
        index: state.index + 1,
        score: score,
        timeLeft: 10,
      );
      emit(next);
      _startTimer(emit, next);
    } else {
      emit(QuizCompleted(score));
    }
  }
}
