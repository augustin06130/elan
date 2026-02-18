import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/providers.dart';
import '../widgets/streak_animation.dart';

class ResultScreen extends ConsumerStatefulWidget {
  final int correctAnswers;
  final String sessionId;

  const ResultScreen({
    super.key,
    required this.correctAnswers,
    required this.sessionId,
  });

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  @override
  void initState() {
    super.initState();
    if (isSuccess) {
      HapticFeedback.heavyImpact();
    }
    // Validate answers and update streak in Firestore
    Future.microtask(() => _validateResults());
  }

  bool get isSuccess =>
      widget.correctAnswers >= AppConstants.requiredCorrectAnswers;

  Future<void> _validateResults() async {
    final session = ref.read(activeSessionProvider);
    final user = ref.read(currentUserProvider).valueOrNull;
    if (session == null || user == null) return;

    try {
      await ref.read(validateAnswersProvider).call(
            session: session,
            user: user,
            correctAnswers: widget.correctAnswers,
          );
      // Clear active session
      ref.read(activeSessionProvider.notifier).state = null;
    } catch (_) {
      // Validation failed silently — streak may not update
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                if (isSuccess) ...[
                  const StreakAnimation()
                      .animate()
                      .fadeIn(duration: 600.ms)
                      .scale(
                        begin: const Offset(0.5, 0.5),
                        end: const Offset(1.0, 1.0),
                        duration: 600.ms,
                        curve: Curves.elasticOut,
                      ),
                  const SizedBox(height: 24),
                  Text(
                    'Bravo !',
                    style:
                        Theme.of(context).textTheme.displayMedium?.copyWith(
                              color: AppColors.primary,
                            ),
                  ).animate().fadeIn(delay: 300.ms),
                  const SizedBox(height: 12),
                  Text(
                    '${widget.correctAnswers}/${AppConstants.questionsPerSession} bonnes réponses',
                    style: Theme.of(context).textTheme.titleMedium,
                  ).animate().fadeIn(delay: 500.ms),
                  const SizedBox(height: 8),
                  Text(
                    'Votre streak continue ! Revenez demain.',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ).animate().fadeIn(delay: 700.ms),
                ] else ...[
                  Icon(
                    Icons.sentiment_dissatisfied,
                    size: 80,
                    color: AppColors.textTertiary,
                  ).animate().fadeIn(duration: 600.ms),
                  const SizedBox(height: 24),
                  Text(
                    'Pas tout à fait...',
                    style:
                        Theme.of(context).textTheme.displayMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${widget.correctAnswers}/${AppConstants.questionsPerSession} bonnes réponses',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Il faut 3/3 pour valider votre streak. '
                    'Demain est un nouveau jour !',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => context.go('/'),
                    child: const Text('Retour à l\'accueil'),
                  ),
                ).animate().fadeIn(delay: 1.seconds),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
