import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/notification_service.dart';
import '../../../data/providers.dart';

class OnboardingState {
  final int preferredTimeStart;
  final int preferredTimeEnd;
  final int readingDuration;

  const OnboardingState({
    this.preferredTimeStart = 8,
    this.preferredTimeEnd = 22,
    this.readingDuration = AppConstants.freeReadingDurationMinutes,
  });

  OnboardingState copyWith({
    int? preferredTimeStart,
    int? preferredTimeEnd,
    int? readingDuration,
  }) {
    return OnboardingState(
      preferredTimeStart: preferredTimeStart ?? this.preferredTimeStart,
      preferredTimeEnd: preferredTimeEnd ?? this.preferredTimeEnd,
      readingDuration: readingDuration ?? this.readingDuration,
    );
  }
}

class OnboardingNotifier extends StateNotifier<OnboardingState> {
  final Ref _ref;

  OnboardingNotifier(this._ref) : super(const OnboardingState());

  void setPreferredTimeStart(int hour) {
    state = state.copyWith(preferredTimeStart: hour);
  }

  void setPreferredTimeEnd(int hour) {
    state = state.copyWith(preferredTimeEnd: hour);
  }

  void setReadingDuration(int minutes) {
    state = state.copyWith(readingDuration: minutes);
  }

  Future<void> completeOnboarding() async {
    // Request notification permissions (shows system dialog)
    await requestNotificationPermission();

    // Save to SharedPreferences as fallback
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);

    // Save to Firestore
    final authUser = _ref.read(authStateProvider).valueOrNull;
    final uid = authUser?.uid;
    if (uid != null) {
      await _ref.read(userRepositoryProvider).updateUserFields(uid, {
        'preferredTimeStart': state.preferredTimeStart,
        'preferredTimeEnd': state.preferredTimeEnd,
        'readingDuration': state.readingDuration,
        'onboardingCompleted': true,
      });
    }
  }
}

final onboardingNotifierProvider =
    StateNotifierProvider<OnboardingNotifier, OnboardingState>((ref) {
  return OnboardingNotifier(ref);
});

final isOnboardingCompletedProvider = FutureProvider<bool>((ref) async {
  // Check Firestore user first
  final user = ref.watch(currentUserProvider).valueOrNull;
  if (user != null) return user.onboardingCompleted;

  // Fallback to SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool('onboarding_completed') ?? false;
});
