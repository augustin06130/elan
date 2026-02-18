import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_page.dart';
import '../widgets/time_slot_picker.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final onboardingState = ref.watch(onboardingNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Page indicator
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: List.generate(4, (index) {
                  return Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: index <= _currentPage
                            ? AppColors.primary
                            : AppColors.cardBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
            ),
            // Pages
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (page) {
                  setState(() => _currentPage = page);
                },
                children: [
                  // Page 1: Welcome
                  OnboardingPage(
                    title: 'Bienvenue sur Élan',
                    description:
                        'Chaque jour, une notification vous invite à lire. '
                        'Vous avez 30 minutes pour commencer. '
                        'Lisez, répondez à 3 questions, et construisez votre streak.',
                    icon: Icons.menu_book_rounded,
                    onNext: _nextPage,
                    buttonText: 'Continuer',
                  ),
                  // Page 2: Time slot
                  _buildTimeSlotPage(onboardingState),
                  // Page 3: Reading duration
                  _buildDurationPage(onboardingState),
                  // Page 4: Notifications + Start
                  _buildNotificationPage(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSlotPage(OnboardingState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.schedule, size: 64, color: AppColors.primary),
          const SizedBox(height: 24),
          Text(
            'Choisissez votre créneau',
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'Vous recevrez une notification aléatoire dans cet intervalle.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          TimeSlotPicker(
            startHour: state.preferredTimeStart,
            endHour: state.preferredTimeEnd,
            onStartChanged: (hour) {
              ref
                  .read(onboardingNotifierProvider.notifier)
                  .setPreferredTimeStart(hour);
            },
            onEndChanged: (hour) {
              ref
                  .read(onboardingNotifierProvider.notifier)
                  .setPreferredTimeEnd(hour);
            },
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _nextPage,
              child: const Text('Continuer'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDurationPage(OnboardingState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.timer, size: 64, color: AppColors.primary),
          const SizedBox(height: 24),
          Text(
            'Durée de lecture',
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'En version gratuite, la durée est de 10 minutes.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          _DurationOption(
            minutes: 10,
            isSelected: state.readingDuration == 10,
            isPremium: false,
            onTap: () => ref
                .read(onboardingNotifierProvider.notifier)
                .setReadingDuration(10),
          ),
          _DurationOption(
            minutes: 15,
            isSelected: state.readingDuration == 15,
            isPremium: true,
            onTap: null,
          ),
          _DurationOption(
            minutes: 20,
            isSelected: state.readingDuration == 20,
            isPremium: true,
            onTap: null,
          ),
          _DurationOption(
            minutes: 30,
            isSelected: state.readingDuration == 30,
            isPremium: true,
            onTap: null,
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _nextPage,
              child: const Text('Continuer'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationPage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_active, size: 64, color: AppColors.primary),
          const SizedBox(height: 24),
          Text(
            'Activez les notifications',
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'Les notifications sont essentielles pour Élan. '
            'Elles vous rappellent de lire chaque jour à un moment aléatoire.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                await ref
                    .read(onboardingNotifierProvider.notifier)
                    .completeOnboarding();
                if (mounted) context.go('/');
              },
              child: const Text('Commencer'),
            ),
          ),
        ],
      ),
    );
  }
}

class _DurationOption extends StatelessWidget {
  final int minutes;
  final bool isSelected;
  final bool isPremium;
  final VoidCallback? onTap;

  const _DurationOption({
    required this.minutes,
    required this.isSelected,
    required this.isPremium,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.cardBorder,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Text(
                '$minutes min',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: isPremium
                          ? AppColors.textTertiary
                          : AppColors.textPrimary,
                    ),
              ),
              const Spacer(),
              if (isPremium)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Premium',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                          fontSize: 12,
                        ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
