import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/question.dart';

class QuestionsState {
  final List<Question> questions;
  final int currentQuestionIndex;
  final String? selectedAnswer;
  final bool hasAnsweredCurrent;
  final int correctAnswers;
  final bool isLoading;
  final bool isFinished;

  const QuestionsState({
    this.questions = const [],
    this.currentQuestionIndex = 0,
    this.selectedAnswer,
    this.hasAnsweredCurrent = false,
    this.correctAnswers = 0,
    this.isLoading = false,
    this.isFinished = false,
  });

  QuestionsState copyWith({
    List<Question>? questions,
    int? currentQuestionIndex,
    String? selectedAnswer,
    bool? hasAnsweredCurrent,
    int? correctAnswers,
    bool? isLoading,
    bool? isFinished,
  }) {
    return QuestionsState(
      questions: questions ?? this.questions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      selectedAnswer: selectedAnswer,
      hasAnsweredCurrent: hasAnsweredCurrent ?? this.hasAnsweredCurrent,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      isLoading: isLoading ?? this.isLoading,
      isFinished: isFinished ?? this.isFinished,
    );
  }
}

class QuestionsNotifier extends StateNotifier<QuestionsState> {
  QuestionsNotifier() : super(const QuestionsState());

  Future<void> loadQuestions(String segmentId) async {
    state = state.copyWith(isLoading: true);

    // TODO: Fetch from repository
    // For now, use placeholder questions
    final questions = [
      Question(
        id: '1',
        segmentId: segmentId,
        questionText: 'Quel est le lieu décrit dans ce passage ?',
        correctAnswer: 'Sion-Vaudémont',
        options: ['Sion-Vaudémont', 'Mont-Saint-Michel', 'Vézelay', 'Chartres'],
      ),
      Question(
        id: '2',
        segmentId: segmentId,
        questionText: 'Que se trouve au sommet de la colline ?',
        correctAnswer: 'Une chapelle de pèlerinage',
        options: [
          'Une chapelle de pèlerinage',
          'Un château fort',
          'Un monastère',
          'Une tour d\'observation',
        ],
      ),
      Question(
        id: '3',
        segmentId: segmentId,
        questionText: 'Dans quelle région se situe la colline ?',
        correctAnswer: 'En Lorraine',
        options: ['En Lorraine', 'En Provence', 'En Bretagne', 'En Alsace'],
      ),
    ];

    state = state.copyWith(
      questions: questions,
      isLoading: false,
      currentQuestionIndex: 0,
      correctAnswers: 0,
      hasAnsweredCurrent: false,
      isFinished: false,
    );
  }

  void selectAnswer(String answer) {
    if (state.hasAnsweredCurrent) return;

    HapticFeedback.mediumImpact();

    final isCorrect =
        answer == state.questions[state.currentQuestionIndex].correctAnswer;

    state = state.copyWith(
      selectedAnswer: answer,
      hasAnsweredCurrent: true,
      correctAnswers:
          isCorrect ? state.correctAnswers + 1 : state.correctAnswers,
    );
  }

  void nextQuestion() {
    final nextIndex = state.currentQuestionIndex + 1;

    if (nextIndex >= AppConstants.questionsPerSession) {
      state = state.copyWith(isFinished: true);
    } else {
      state = state.copyWith(
        currentQuestionIndex: nextIndex,
        hasAnsweredCurrent: false,
        selectedAnswer: null,
      );
    }
  }
}

final questionsProvider =
    StateNotifierProvider<QuestionsNotifier, QuestionsState>((ref) {
  return QuestionsNotifier();
});
