import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';

class StreakCounter extends StatelessWidget {
  final int streak;
  final int badgeLevel;

  const StreakCounter({
    super.key,
    required this.streak,
    required this.badgeLevel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Flame icon
        Icon(
          Icons.local_fire_department,
          size: 72,
          color: streak > 0 ? AppColors.primary : AppColors.textTertiary,
        )
            .animate(
              onPlay: (controller) => controller.repeat(),
            )
            .shimmer(
              duration: 2.seconds,
              color: streak > 0
                  ? AppColors.primaryLight.withValues(alpha: 0.3)
                  : Colors.transparent,
            ),
        const SizedBox(height: 8),
        // Streak number
        Text(
          '$streak',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: 48,
                fontWeight: FontWeight.w800,
                color: streak > 0 ? AppColors.primary : AppColors.textTertiary,
              ),
        ),
        Text(
          streak == 1 ? 'jour consécutif' : 'jours consécutifs',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        // Badge
        if (badgeLevel > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _badgeColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.military_tech, size: 18, color: _badgeColor),
                const SizedBox(width: 4),
                Text(
                  AppConstants.badgeNames[badgeLevel] ?? '',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: _badgeColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Color get _badgeColor {
    if (badgeLevel >= 100) return AppColors.badgeGold;
    if (badgeLevel >= 50) return AppColors.badgeSilver;
    return AppColors.badgeBronze;
  }
}
