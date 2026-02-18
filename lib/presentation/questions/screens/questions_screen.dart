import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../providers/questions_provider.dart';
import '../widgets/question_card.dart';

class QuestionsScreen extends ConsumerStatefulWidget {
  final String segmentId;
  final String sessionId;

  const QuestionsScreen({
    super.key,
    required this.segmentId,
    required this.sessionId,
  });

  @override
  ConsumerState<QuestionsScreen> createState() => _QuestionsScreenState();
}

class _QuestionsScreenState extends ConsumerState<QuestionsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref
          .read(questionsProvider.notifier)
          .loadQuestions(widget.segmentId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(questionsProvider);

    ref.listen<QuestionsState>(questionsProvider, (prev, next) {
      if (next.isFinished && !(prev?.isFinished ?? false)) {
        context.pushReplacement('/result', extra: {
          'correctAnswers': next.correctAnswers,
          'sessionId': widget.sessionId,
        });
      }
    });

    if (state.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    if (state.questions.isEmpty) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.error),
              const SizedBox(height: 16),
              const Text('Aucune question disponible'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/'),
                child: const Text('Retour'),
              ),
            ],
          ),
        ),
      );
    }

    final currentQuestion = state.questions[state.currentQuestionIndex];

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(
            'Question ${state.currentQuestionIndex + 1}/${state.questions.length}',
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: QuestionCard(
              question: currentQuestion,
              selectedAnswer: state.selectedAnswer,
              hasAnswered: state.hasAnsweredCurrent,
              onSelectAnswer: (answer) {
                ref.read(questionsProvider.notifier).selectAnswer(answer);
              },
              onNext: () {
                ref.read(questionsProvider.notifier).nextQuestion();
              },
            ),
          ),
        ),
      ),
    );
  }
}
