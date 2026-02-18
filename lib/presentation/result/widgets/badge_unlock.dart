import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';

class BadgeUnlock extends StatelessWidget {
  final int badgeLevel;

  const BadgeUnlock({super.key, required this.badgeLevel});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _badgeColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _badgeColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.military_tech, size: 64, color: _badgeColor)
              .animate()
              .rotate(duration: 800.ms, begin: -0.1, end: 0.0)
              .scale(
                begin: const Offset(0.0, 0.0),
                end: const Offset(1.0, 1.0),
                duration: 800.ms,
                curve: Curves.elasticOut,
              ),
          const SizedBox(height: 12),
          Text(
            'Nouveau badge !',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: _badgeColor,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            AppConstants.badgeNames[badgeLevel] ?? '',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: _badgeColor,
                  fontWeight: FontWeight.w700,
                ),
          ),
          Text(
            '$badgeLevel jours de streak',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Color get _badgeColor {
    if (badgeLevel >= 100) return AppColors.badgeGold;
    if (badgeLevel >= 50) return AppColors.badgeSilver;
    return AppColors.badgeBronze;
  }
}
