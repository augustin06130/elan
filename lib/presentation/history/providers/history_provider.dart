import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/reading_session.dart';

class HistoryState {
  final bool isPremium;
  final int currentStreak;
  final int maxStreak;
  final int totalDays;
  final int successRate;
  final List<ReadingSession> sessions;

  const HistoryState({
    this.isPremium = false,
    this.currentStreak = 0,
    this.maxStreak = 0,
    this.totalDays = 0,
    this.successRate = 0,
    this.sessions = const [],
  });
}

class HistoryNotifier extends StateNotifier<HistoryState> {
  HistoryNotifier() : super(const HistoryState());

  Future<void> loadHistory(String userId) async {
    // TODO: Fetch from repository
  }
}

final historyProvider =
    StateNotifierProvider<HistoryNotifier, HistoryState>((ref) {
  return HistoryNotifier();
});
