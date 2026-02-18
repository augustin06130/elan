import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/providers.dart';
import '../../../domain/entities/reading_session.dart';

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
  final Ref _ref;
  Timer? _timer;
  ReadingSession? _session;

  ReadingSessionNotifier(this._ref) : super(const ReadingSessionState());

  Future<void> startSession(String segmentId, String sessionId) async {
    state = state.copyWith(
      segmentId: segmentId,
      sessionId: sessionId,
      isLoading: true,
    );

    try {
      // Fetch segment text from Firestore
      final segment =
          await _ref.read(readingRepositoryProvider).getSegment(segmentId);

      // Get user's reading duration
      final user = _ref.read(currentUserProvider).valueOrNull;
      final durationMinutes = user?.isPremium == true
          ? (user?.readingDuration ?? AppConstants.freeReadingDurationMinutes)
          : AppConstants.freeReadingDurationMinutes;
      final totalSeconds = durationMinutes * 60;

      // Keep reference to active session
      _session = _ref.read(activeSessionProvider);

      state = state.copyWith(
        segmentText: segment.text,
        totalSeconds: totalSeconds,
        remainingSeconds: totalSeconds,
        isLoading: false,
      );

      _startTimer();
    } catch (e) {
      state = state.copyWith(
        segmentText: 'Erreur de chargement du texte.',
        isLoading: false,
      );
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.isPaused) return;

      if (state.remainingSeconds <= 1) {
        timer.cancel();
        state = state.copyWith(remainingSeconds: 0, isCompleted: true);
        _completeSession();
      } else {
        state = state.copyWith(remainingSeconds: state.remainingSeconds - 1);
      }
    });
  }

  Future<void> _completeSession() async {
    if (_session == null) return;
    try {
      final completed = await _ref
          .read(completeReadingSessionProvider)
          .call(_session!);
      // Update active session with completedAt
      _ref.read(activeSessionProvider.notifier).state = completed;
      _session = completed;
    } catch (_) {
      // Session completion failed silently — will retry on next app open
    }
  }

  void pauseTimer() {
    state = state.copyWith(isPaused: true);
  }

  void resumeTimer() {
    state = state.copyWith(isPaused: false);
  }

  void failSession() {
    _timer?.cancel();
    if (_session != null) {
      // Mark session as failed in Firestore
      final failedSession = _session!.copyWith(
        completedAt: DateTime.now(),
        isSuccessful: false,
      );
      _ref.read(readingRepositoryProvider).updateSession(failedSession);
      _ref.read(activeSessionProvider.notifier).state = null;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final readingSessionProvider =
    StateNotifierProvider<ReadingSessionNotifier, ReadingSessionState>((ref) {
  return ReadingSessionNotifier(ref);
});
