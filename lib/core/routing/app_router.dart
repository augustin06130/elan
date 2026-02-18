import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../presentation/auth/screens/auth_screen.dart';
import '../../presentation/home/screens/home_screen.dart';
import '../../presentation/onboarding/screens/onboarding_screen.dart';
import '../../presentation/reading/screens/reading_screen.dart';
import '../../presentation/questions/screens/questions_screen.dart';
import '../../presentation/result/screens/result_screen.dart';
import '../../presentation/history/screens/history_screen.dart';
import '../../presentation/paywall/screens/paywall_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final currentUser = ref.watch(currentUserProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isAuthRoute = state.matchedLocation == '/auth';
      final isOnboardingRoute = state.matchedLocation == '/onboarding';

      // Not logged in → auth screen
      if (!isLoggedIn && !isAuthRoute) return '/auth';
      if (isLoggedIn && isAuthRoute) return '/';

      // Logged in but onboarding not completed → onboarding screen
      final user = currentUser.valueOrNull;
      if (isLoggedIn &&
          user != null &&
          !user.onboardingCompleted &&
          !isOnboardingRoute) {
        return '/onboarding';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/reading',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return ReadingScreen(
            segmentId: extra?['segmentId'] as String? ?? '',
            sessionId: extra?['sessionId'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: '/questions',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return QuestionsScreen(
            segmentId: extra?['segmentId'] as String? ?? '',
            sessionId: extra?['sessionId'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: '/result',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return ResultScreen(
            correctAnswers: extra?['correctAnswers'] as int? ?? 0,
            sessionId: extra?['sessionId'] as String? ?? '',
          );
        },
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: '/paywall',
        builder: (context, state) => const PaywallScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page introuvable : ${state.error}'),
      ),
    ),
  );
});
