import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/entities/reading_session.dart';

class HistoryState {
  final bool isPremium;
  final int currentStreak;
  final int maxStreak;
  final int totalDays;
  final int successRate;
  final List<ReadingSession> sessions;
  final bool isLoading;

  const HistoryState({
    this.isPremium = false,
    this.currentStreak = 0,
    this.maxStreak = 0,
    this.totalDays = 0,
    this.successRate = 0,
    this.sessions = const [],
    this.isLoading = false,
  });

  HistoryState copyWith({
    bool? isPremium,
    int? currentStreak,
    int? maxStreak,
    int? totalDays,
    int? successRate,
    List<ReadingSession>? sessions,
    bool? isLoading,
  }) {
    return HistoryState(
      isPremium: isPremium ?? this.isPremium,
      currentStreak: currentStreak ?? this.currentStreak,
      maxStreak: maxStreak ?? this.maxStreak,
      totalDays: totalDays ?? this.totalDays,
      successRate: successRate ?? this.successRate,
      sessions: sessions ?? this.sessions,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class HistoryNotifier extends StateNotifier<HistoryState> {
  final Ref _ref;

  HistoryNotifier(this._ref) : super(const HistoryState()) {
    _init();
  }

  Future<void> _init() async {
    final user = _ref.read(currentUserProvider).valueOrNull;
    if (user == null) return;

    state = state.copyWith(
      isPremium: user.isPremium,
      currentStreak: user.streak,
      isLoading: true,
    );

    if (!user.isPremium) {
      state = state.copyWith(isLoading: false);
      return;
    }

    try {
      final sessions = await _ref
          .read(readingRepositoryProvider)
          .getUserSessions(user.uid);

      // Compute stats
      final totalDays = sessions.length;
      final successfulDays =
          sessions.where((s) => s.isSuccessful).length;
      final successRate =
          totalDays > 0 ? (successfulDays * 100 ~/ totalDays) : 0;

      // Compute max streak from sessions sorted by date
      int maxStreak = 0;
      int currentRun = 0;
      final sorted = List<ReadingSession>.from(sessions)
        ..sort((a, b) => a.date.compareTo(b.date));
      for (final session in sorted) {
        if (session.isSuccessful) {
          currentRun++;
          if (currentRun > maxStreak) maxStreak = currentRun;
        } else {
          currentRun = 0;
        }
      }

      state = state.copyWith(
        sessions: sessions,
        totalDays: totalDays,
        successRate: successRate,
        maxStreak: maxStreak,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }
}

final historyProvider =
    StateNotifierProvider<HistoryNotifier, HistoryState>((ref) {
  return HistoryNotifier(ref);
});
