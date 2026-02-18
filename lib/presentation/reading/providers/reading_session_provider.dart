import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';

class ReadingSessionState {
  final String segmentId;
  final String sessionId;
  final String segmentText;
  final int remainingSeconds;
  final int totalSeconds;
  final bool isLoading;
  final bool isCompleted;
  final bool isPaused;

  const ReadingSessionState({
    this.segmentId = '',
    this.sessionId = '',
    this.segmentText = '',
    this.remainingSeconds = 0,
    this.totalSeconds = 0,
    this.isLoading = false,
    this.isCompleted = false,
    this.isPaused = false,
  });

  ReadingSessionState copyWith({
    String? segmentId,
    String? sessionId,
    String? segmentText,
    int? remainingSeconds,
    int? totalSeconds,
    bool? isLoading,
    bool? isCompleted,
    bool? isPaused,
  }) {
    return ReadingSessionState(
      segmentId: segmentId ?? this.segmentId,
      sessionId: sessionId ?? this.sessionId,
      segmentText: segmentText ?? this.segmentText,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      isLoading: isLoading ?? this.isLoading,
      isCompleted: isCompleted ?? this.isCompleted,
      isPaused: isPaused ?? this.isPaused,
    );
  }
}

class ReadingSessionNotifier extends StateNotifier<ReadingSessionState> {
  Timer? _timer;

  ReadingSessionNotifier() : super(const ReadingSessionState());

  Future<void> startSession(String segmentId, String sessionId) async {
    state = state.copyWith(
      segmentId: segmentId,
      sessionId: sessionId,
      isLoading: true,
    );

    // TODO: Fetch segment text from repository
    // For now, use placeholder text
    const placeholderText =
        'Il est des lieux où souffle l\'esprit. Il est des lieux qui tirent l\'âme de sa léthargie, '
        'des lieux enveloppés, baignés de mystère, élus de toute éternité pour être le siège de '
        'l\'émotion religieuse. L\'étroite plate-forme de Sion-Vaudémont, en Lorraine, '
        'est un de ces lieux qui inspirent. C\'est une colline inspirée.\n\n'
        'Quand je la vis pour la première fois, elle se présentait avec les traits d\'une '
        'haute falaise dominant un vaste panorama de bois, de villages et de prairies. '
        'Au sommet, une chapelle de pèlerinage, quelques arbres, une maison de gardien, '
        'et surtout un silence qui saisissait l\'âme.\n\n'
        'La colline inspirée... Je ne sais pas de mots qui soient plus beaux, plus riches, '
        'qui nous proposent une plus haute image. Quelle merveille que cette colline éternelle '
        'où depuis les temps les plus anciens des hommes sont venus avec leurs prières !\n\n'
        'Sur cette colline, le vent du ciel et le sentiment du divin vous saisissent. '
        'On y éprouve un besoin de s\'élever, de marcher dans le ciel. '
        'C\'est comme si l\'on entendait une voix qui vous dit : « Monte plus haut. »';

    final totalSeconds = AppConstants.freeReadingDurationMinutes * 60;

    state = state.copyWith(
      segmentText: placeholderText,
      totalSeconds: totalSeconds,
      remainingSeconds: totalSeconds,
      isLoading: false,
    );

    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.isPaused) return;

      if (state.remainingSeconds <= 1) {
        timer.cancel();
        state = state.copyWith(remainingSeconds: 0, isCompleted: true);
      } else {
        state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
      }
    });
  }

  void pauseTimer() {
    state = state.copyWith(isPaused: true);
  }

  void resumeTimer() {
    state = state.copyWith(isPaused: false);
  }

  void failSession() {
    _timer?.cancel();
    // TODO: Update session in Firestore as failed
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final readingSessionProvider =
    StateNotifierProvider<ReadingSessionNotifier, ReadingSessionState>((ref) {
  return ReadingSessionNotifier();
});
