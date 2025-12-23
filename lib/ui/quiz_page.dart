import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/quiz_bloc.dart';
import '../bloc/quiz_event.dart';
import '../bloc/quiz_state.dart';

class QuizPage extends StatelessWidget {
  const QuizPage({super.key});

  Color getColor(String option, QuizLoaded state) {
    final correct = state.questions[state.index].correctAnswer;

    if (!state.isAnswered) return Colors.white;
    if (option == correct) return Colors.green;
    if (option == state.selectedAnswer) return Colors.red;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz')),
      body: BlocBuilder<QuizBloc, QuizState>(
        builder: (context, state) {
          if (state is QuizInitial) {
            context.read<QuizBloc>().add(LoadQuizEvent());
            return const Center(child: CircularProgressIndicator());
          }

          if (state is QuizLoaded) {
            final q = state.questions[state.index];

            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Progress
                  Text(
                    'Question ${state.index + 1} / ${state.questions.length}',
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 10),

                  // Timer
                  Text(
                    'Time Left: ${state.timeLeft}s',
                    style: const TextStyle(
                        fontSize: 18, color: Colors.red),
                  ),
                  const SizedBox(height: 20),

                  Text(q.question,
                      style: const TextStyle(fontSize: 20)),
                  const SizedBox(height: 20),

                  for (var option
                  in [q.optionA, q.optionB, q.optionC, q.optionD])
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: getColor(option, state),
                          disabledBackgroundColor: getColor(option, state),
                          padding: const EdgeInsets.all(16),
                        ),
                        onPressed: state.isAnswered
                            ? null
                            : () => context
                            .read<QuizBloc>()
                            .add(AnswerSelectedEvent(option)),
                        child: Text(option),
                      ),
                    ),
                ],
              ),
            );
          }

          if (state is QuizCompleted) {
            return Center(
              child: Text(
                'Final Score: ${state.score}',
                style: const TextStyle(fontSize: 24),
              ),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }
}
