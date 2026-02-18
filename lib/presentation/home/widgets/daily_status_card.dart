import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../providers/home_provider.dart';

class DailyStatusCard extends StatelessWidget {
  final DailyStatus status;
  final VoidCallback onStartReading;

  const DailyStatusCard({
    super.key,
    required this.status,
    required this.onStartReading,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              _statusIcon,
              size: 48,
              color: _statusColor,
            ),
            const SizedBox(height: 16),
            Text(
              _statusTitle,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _statusSubtitle,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (status == DailyStatus.readyToRead) ...[
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onStartReading,
                  child: const Text('Commencer la lecture'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData get _statusIcon {
    switch (status) {
      case DailyStatus.waitingForNotification:
        return Icons.notifications_none;
      case DailyStatus.readyToRead:
        return Icons.menu_book;
      case DailyStatus.completed:
        return Icons.check_circle;
      case DailyStatus.failed:
        return Icons.cancel;
    }
  }

  Color get _statusColor {
    switch (status) {
      case DailyStatus.waitingForNotification:
        return AppColors.textTertiary;
      case DailyStatus.readyToRead:
        return AppColors.primary;
      case DailyStatus.completed:
        return AppColors.success;
      case DailyStatus.failed:
        return AppColors.error;
    }
  }

  String get _statusTitle {
    switch (status) {
      case DailyStatus.waitingForNotification:
        return 'En attente';
      case DailyStatus.readyToRead:
        return 'C\'est l\'heure de lire !';
      case DailyStatus.completed:
        return 'Lecture du jour complétée';
      case DailyStatus.failed:
        return 'Session échouée';
    }
  }

  String get _statusSubtitle {
    switch (status) {
      case DailyStatus.waitingForNotification:
        return 'Votre notification arrivera dans votre créneau horaire.';
      case DailyStatus.readyToRead:
        return 'Vous avez 30 minutes pour commencer votre lecture.';
      case DailyStatus.completed:
        return 'Bravo ! Revenez demain pour continuer votre streak.';
      case DailyStatus.failed:
        return 'Pas de lecture aujourd\'hui. Demain est un nouveau jour !';
    }
  }
}
