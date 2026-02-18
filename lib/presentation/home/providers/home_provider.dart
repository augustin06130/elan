import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/reading_session.dart';

enum DailyStatus {
  waitingForNotification,
  readyToRead,
  completed,
  failed,
}

class HomeState {
  final int streak;
  final int badgeLevel;
  final bool isPremium;
  final DailyStatus dailyStatus;
  final ReadingSession? currentSession;

  const HomeState({
    this.streak = 0,
    this.badgeLevel = 0,
    this.isPremium = false,
    this.dailyStatus = DailyStatus.waitingForNotification,
    this.currentSession,
  });

  HomeState copyWith({
    int? streak,
    int? badgeLevel,
    bool? isPremium,
    DailyStatus? dailyStatus,
    ReadingSession? currentSession,
  }) {
    return HomeState(
      streak: streak ?? this.streak,
      badgeLevel: badgeLevel ?? this.badgeLevel,
      isPremium: isPremium ?? this.isPremium,
      dailyStatus: dailyStatus ?? this.dailyStatus,
      currentSession: currentSession ?? this.currentSession,
    );
  }
}

class HomeNotifier extends StateNotifier<HomeState> {
  HomeNotifier() : super(const HomeState());

  Future<void> startReading() async {
    // Will be connected to use cases once business logic is complete
    // For now, create a mock session
    final session = ReadingSession(
      id: 'mock-session',
      userId: 'mock-user',
      segmentId: 'mock-segment',
      date: DateTime.now(),
      startedAt: DateTime.now(),
    );
    state = state.copyWith(
      currentSession: session,
      dailyStatus: DailyStatus.readyToRead,
    );
  }

  void setDailyStatus(DailyStatus status) {
    state = state.copyWith(dailyStatus: status);
  }

  void updateFromUser({
    required int streak,
    required int badgeLevel,
    required bool isPremium,
  }) {
    state = state.copyWith(
      streak: streak,
      badgeLevel: badgeLevel,
      isPremium: isPremium,
    );
  }
}

final homeProvider = StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  return HomeNotifier();
});
