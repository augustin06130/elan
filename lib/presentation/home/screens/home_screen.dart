import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../providers/home_provider.dart';
import '../widgets/streak_counter.dart';
import '../widgets/daily_status_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Élan',
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: AppColors.primary,
                fontSize: 24,
              ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => context.push('/history'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              _showSettings(context, ref);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 24),
              // Streak display
              StreakCounter(
                streak: homeState.streak,
                badgeLevel: homeState.badgeLevel,
              ),
              const SizedBox(height: 32),
              // Daily status
              DailyStatusCard(
                status: homeState.dailyStatus,
                onStartReading: () async {
                  await ref.read(homeProvider.notifier).startReading();
                  if (context.mounted) {
                    final session = ref.read(homeProvider).currentSession;
                    if (session != null) {
                      context.push('/reading', extra: {
                        'segmentId': session.segmentId,
                        'sessionId': session.id,
                      });
                    }
                  }
                },
              ),
              const Spacer(),
              // Premium upsell for free users
              if (!homeState.isPremium)
                TextButton(
                  onPressed: () => context.push('/paywall'),
                  child: Text(
                    'Passer à Premium',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSettings(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Paramètres',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              ListTile(
                leading: const Icon(Icons.schedule),
                title: const Text('Créneau horaire'),
                subtitle: const Text('Modifier votre créneau de notification'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Lier un compte'),
                subtitle: const Text('Google ou Apple'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Déconnexion'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
