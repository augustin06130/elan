import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../auth/providers/auth_provider.dart';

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
    // Save to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);

    // Save to Firestore via user repository
    final authState = _ref.read(authStateProvider);
    final uid = authState.valueOrNull?.uid;
    if (uid != null) {
      // Will be connected to UserRepository once data layer is complete
      // For now, just save locally
      await prefs.setInt('preferred_time_start', state.preferredTimeStart);
      await prefs.setInt('preferred_time_end', state.preferredTimeEnd);
      await prefs.setInt('reading_duration', state.readingDuration);
    }
  }
}

final onboardingNotifierProvider =
    StateNotifierProvider<OnboardingNotifier, OnboardingState>((ref) {
  return OnboardingNotifier(ref);
});

final isOnboardingCompletedProvider = FutureProvider<bool>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool('onboarding_completed') ?? false;
});
