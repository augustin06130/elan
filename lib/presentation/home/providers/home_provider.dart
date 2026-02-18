import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/entities/reading_session.dart';
import '../../../domain/entities/segment.dart';
import '../../../domain/usecases/reading/start_reading_session.dart';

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
  final Segment? currentSegment;
  final bool isLoading;
  final String? error;

  const HomeState({
    this.streak = 0,
    this.badgeLevel = 0,
    this.isPremium = false,
    this.dailyStatus = DailyStatus.waitingForNotification,
    this.currentSession,
    this.currentSegment,
    this.isLoading = false,
    this.error,
  });

  HomeState copyWith({
    int? streak,
    int? badgeLevel,
    bool? isPremium,
    DailyStatus? dailyStatus,
    ReadingSession? currentSession,
    Segment? currentSegment,
    bool? isLoading,
    String? error,
  }) {
    return HomeState(
      streak: streak ?? this.streak,
      badgeLevel: badgeLevel ?? this.badgeLevel,
      isPremium: isPremium ?? this.isPremium,
      dailyStatus: dailyStatus ?? this.dailyStatus,
      currentSession: currentSession ?? this.currentSession,
      currentSegment: currentSegment ?? this.currentSegment,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class HomeNotifier extends StateNotifier<HomeState> {
  final Ref _ref;

  HomeNotifier(this._ref) : super(const HomeState()) {
    _init();
  }

  void _init() {
    // Listen to Firestore user changes
    _ref.listen<AsyncValue>(currentUserProvider, (_, next) {
      final user = next.valueOrNull;
      if (user != null) {
        state = state.copyWith(
          streak: user.streak,
          badgeLevel: user.badgeLevel,
          isPremium: user.isPremium,
        );
        _checkTodaySession(user.uid);
      }
    }, fireImmediately: true);
  }

  Future<void> _checkTodaySession(String userId) async {
    try {
      final session = await _ref
          .read(readingRepositoryProvider)
          .getTodaySession(userId);
      if (session != null) {
        if (session.completedAt != null) {
          state = state.copyWith(
            dailyStatus: DailyStatus.completed,
            currentSession: session,
          );
        } else {
          // Session started but not completed — user can resume
          state = state.copyWith(
            dailyStatus: DailyStatus.readyToRead,
            currentSession: session,
          );
        }
      } else {
        state = state.copyWith(dailyStatus: DailyStatus.readyToRead);
      }
    } catch (_) {
      state = state.copyWith(dailyStatus: DailyStatus.readyToRead);
    }
  }

  Future<void> startReading() async {
    final user = _ref.read(currentUserProvider).valueOrNull;
    if (user == null) return;

    state = state.copyWith(isLoading: true, error: null);
    try {
      final result =
          await _ref.read(startReadingSessionProvider).call(user);
      // Store active session for other screens
      _ref.read(activeSessionProvider.notifier).state = result.session;
      state = state.copyWith(
        currentSession: result.session,
        currentSegment: result.segment,
        dailyStatus: DailyStatus.readyToRead,
        isLoading: false,
      );
    } on AlreadyReadTodayException {
      state = state.copyWith(
        isLoading: false,
        dailyStatus: DailyStatus.completed,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setDailyStatus(DailyStatus status) {
    state = state.copyWith(dailyStatus: status);
  }
}

final homeProvider = StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  return HomeNotifier(ref);
});
